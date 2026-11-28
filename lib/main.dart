import 'package:flutter/material.dart';
import 'app_state.dart';
import 'screens/main_shell.dart';

void main() => runApp(const MediStoreApp());

class MediStoreApp extends StatefulWidget {
  const MediStoreApp({super.key});

  @override
  State<MediStoreApp> createState() => _MediStoreAppState();
}

class _MediStoreAppState extends State<MediStoreApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: MaterialApp(
        title: 'MediStore',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)),
        ),
        home: const MainShell(),
      ),
    );
  }
}
