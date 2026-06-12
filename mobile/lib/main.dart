import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'injection/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Locale data for Uzbek date formatting on certificates.
  await initializeDateFormatting('uz', null);
  await configureDependencies();
  runApp(const ChatBotAcademyApp());
}
