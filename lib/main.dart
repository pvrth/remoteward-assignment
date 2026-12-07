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
    create: (_) {
      final auth = di<AuthService>();
      final user = auth.currentUser;
      return AppBloc(di(), di(), di(), di(), di())
        ..add(Booted(user?.email ?? user?.uid));
    },
    child: MaterialApp(
      title: 'Fieldnote · Feedback',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xffFFFAF5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffB85E2A),
          brightness: Brightness.light,
        ),
        fontFamily: 'DMSans',
        textTheme: ThemeData.light().textTheme
            .apply(fontFamily: 'DMSans')
            .copyWith(
              displayLarge: const TextStyle(
                fontFamily: 'Newsreader',
                fontWeight: FontWeight.w500,
                letterSpacing: -1.1,
              ),
              displayMedium: const TextStyle(
                fontFamily: 'Newsreader',
                fontWeight: FontWeight.w500,
                letterSpacing: -.8,
              ),
              headlineLarge: const TextStyle(
                fontFamily: 'Newsreader',
                fontWeight: FontWeight.w500,
                letterSpacing: -.7,
              ),
              headlineMedium: const TextStyle(
                fontFamily: 'Newsreader',
                fontWeight: FontWeight.w500,
                letterSpacing: -.5,
              ),
              titleLarge: const TextStyle(
                fontFamily: 'DMSans',
                fontWeight: FontWeight.w700,
              ),
              bodyLarge: const TextStyle(
                fontFamily: 'DMSans',
                fontWeight: FontWeight.w400,
              ),
              bodyMedium: const TextStyle(
                fontFamily: 'DMSans',
                fontWeight: FontWeight.w400,
              ),
              labelLarge: const TextStyle(
                fontFamily: 'DMSans',
                fontWeight: FontWeight.w600,
              ),
            ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xffFFFAF5),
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
            borderSide: const BorderSide(color: Color(0xffEFE3D8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffB85E2A), width: 1.5),
          ),
        ),
      ),
      home: const AppShell(),
    ),
  );
}
