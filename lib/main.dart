import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'data/services.dart';
import 'logic/app_bloc.dart';
import 'ui/app_shell.dart';

final di = GetIt.instance;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthService();
  await auth.initialize();
  await auth.verifyCurrentOwner();
  di.registerSingleton<AuthService>(auth);
  di.registerLazySingleton<FeedbackDatabase>(FeedbackDatabase.new);
  di.registerLazySingleton<MediaService>(MediaService.new);
  di.registerLazySingleton<SecurityService>(SecurityService.new);
  di.registerLazySingleton<ExportService>(ExportService.new);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        AppBloc(di(), di(), di(), di(), di())
          ..add(Booted(di<AuthService>().currentUser?.email)),
    child: MaterialApp(
      title: 'Fieldnote · Feedback',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xffF7F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff315C4C),
          brightness: Brightness.light,
        ),
        fontFamily: 'sans-serif',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xffF5F6F2),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffE8EBE5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xff315C4C), width: 1.5),
          ),
        ),
      ),
      home: const AppShell(),
    ),
  );
}
