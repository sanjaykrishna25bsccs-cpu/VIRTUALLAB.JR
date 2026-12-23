import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final appState = AppState(storage);
  await appState.load();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const VirtualLabApp(),
    ),
  );
}
