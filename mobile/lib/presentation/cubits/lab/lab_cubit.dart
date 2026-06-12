import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/assistant_models.dart';
import '../../../data/repositories/assistant_repository.dart';

part 'lab_state.dart';

/// Loads the AI-Lab landing data: project templates (no-code↔code starters)
/// and the learner's own bot projects.
class LabCubit extends Cubit<LabState> {
  LabCubit(this._repo) : super(const LabState());

  final AssistantRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: LabStatus.loading));
    try {
      final results = await Future.wait([_repo.templates(), _repo.projects()]);
      emit(state.copyWith(
        status: LabStatus.loaded,
        templates: results[0] as List<ProjectTemplate>,
        projects: results[1] as List<BotProject>,
      ));
    } catch (e) {
      emit(state.copyWith(status: LabStatus.error, message: '$e'));
    }
  }

  Future<BotProject?> createFromTemplate(String slug) async {
    try {
      final project = await _repo.createFromTemplate(slug);
      emit(state.copyWith(projects: [project, ...state.projects]));
      return project;
    } catch (e) {
      emit(state.copyWith(message: '$e'));
      return null;
    }
  }

  Future<void> deleteProject(int id) async {
    await _repo.deleteProject(id);
    emit(state.copyWith(
      projects: state.projects.where((p) => p.id != id).toList(),
    ));
  }
}
