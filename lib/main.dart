import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_colors.dart';
import 'data/local_repository.dart';
import 'features/home/home_view_model.dart';
import 'features/home/home_view.dart';
import 'features/account/account_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = LocalRepository(await SharedPreferences.getInstance());
  runApp(MyApp(repository: repo));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});
  final LocalRepository repository;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: repository),
      ChangeNotifierProvider(create: (_) => HomeViewModel(repository)),
      ChangeNotifierProvider(create: (_) => AccountViewModel(repository)),
    ],
    child: MaterialApp(
      title: 'Foodgo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ).copyWith(primary: AppColors.primary, surface: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(56, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: const SplashView(),
    ),
  );
}

class SplashView extends StatefulWidget {
  const SplashView({super.key});
  @override
  State<SplashView> createState() => _SplashState();
}

class _SplashState extends State<SplashView> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 1100), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const HomeView()),
      );
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF939B), AppColors.primary],
        ),
      ),
      child: Stack(
        children: [
          const Center(
            child: Text(
              'Foodgo',
              style: TextStyle(
                fontFamily: 'Lobster-Regular',
                fontSize: 58,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -28,
            child: Image.asset('assets/images/b2.png', width: 240),
          ),
        ],
      ),
    ),
  );
}
