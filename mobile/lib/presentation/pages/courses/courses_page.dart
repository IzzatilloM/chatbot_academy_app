import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_search_bar.dart';
import '../../../data/models/category_model.dart';
import '../../../injection/injection.dart';
import '../../cubits/catalog/catalog_cubit.dart';
import '../../widgets/course_row_card.dart';

/// Courses tab: searchable, category-filterable catalogue.
class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CatalogCubit>()..load(),
      child: const _CoursesView(),
    );
  }
}

class _CoursesView extends StatelessWidget {
  const _CoursesView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CatalogCubit>();
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 64,
          title: Text('Kurslar katalogi', style: AppTextStyles.h2),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: AppSearchBar(
              onChanged: (q) => cubit.search(q),
              onSubmitted: (q) => cubit.search(q),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _CategoryChips()),
        BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) {
            if (state.status == CatalogStatus.loading) {
              return const SliverToBoxAdapter(child: _LoadingList());
            }
            if (state.courses.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, 110),
              sliver: SliverList.separated(
                itemCount: state.courses.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) {
                  final c = state.courses[i];
                  return CourseRowCard(
                    course: c,
                    onTap: () => context.push('/course/${c.slug}'),
                  )
                      .animate()
                      .fadeIn(delay: (40 * i).ms, duration: 300.ms)
                      .slideY(begin: 0.1);
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      buildWhen: (p, c) =>
          p.categories != c.categories || p.selectedCategory != c.selectedCategory,
      builder: (context, state) {
        final cubit = context.read<CatalogCubit>();
        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            children: [
              _Chip(
                label: 'Barchasi',
                selected: state.selectedCategory == null,
                onTap: () => cubit.selectCategory(null),
              ),
              for (final CategoryModel cat in state.categories)
                _Chip(
                  label: cat.name,
                  selected: state.selectedCategory == cat.slug,
                  onTap: () => cubit.selectCategory(cat.slug),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            color: selected ? null : AppColors.surface,
            borderRadius: AppRadius.rFull,
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.body2.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Shimmer.fromColors(
        baseColor: AppColors.surface,
        highlightColor: AppColors.surfaceVariant,
        child: Column(
          children: List.generate(
            5,
            (_) => Container(
              height: 120,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.rLg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              size: 56, color: AppColors.textHint),
          const SizedBox(height: AppSpacing.md),
          Text('Hech narsa topilmadi', style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.xs),
          Text('Boshqa kalit so\'z bilan qidirib ko\'ring',
              style: AppTextStyles.body2),
        ],
      ),
    );
  }
}
