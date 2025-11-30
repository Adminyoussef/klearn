import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/app_state.dart';
import 'package:klearn/screens/welcome_page.dart';
import 'package:klearn/screens/dashboard_page.dart';
import 'package:klearn/screens/arithmetics_page.dart';
import 'package:klearn/screens/word_builder_page.dart';

void main() => runApp(
      ProviderScope(child: MyApp()),
    );

class MyApp extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appTheme = ref.watch(themeProvider);

    final baseTextTheme = Theme.of(context).textTheme;

    final lightTheme = ThemeData(
      brightness: Brightness.light,
      fontFamily: 'Raleway',
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple.shade200),
      scaffoldBackgroundColor: const Color(0xFFF7ECFF),
      textTheme: baseTextTheme.apply(
        bodyColor: Colors.blue[700],
        displayColor: Colors.grey[600],
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
    );

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Raleway',
      colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark),
      scaffoldBackgroundColor: const Color(0xFF121212),
      textTheme: baseTextTheme.apply(
        bodyColor: Colors.grey[100],
        displayColor: Colors.grey[300],
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );

    return GetMaterialApp(
      title: 'Kids Learning',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: appTheme == AppTheme.light ? ThemeMode.light : ThemeMode.dark,
      initialRoute: '/welcome',
      getPages: [
        GetPage(name: '/welcome', page: () => const WelcomePage()),
        GetPage(name: '/dashboard', page: () => DashboardPage()),
        GetPage(name: '/arithmetics', page: () => ArithmeticsPage()),
        GetPage(name: '/word-builder', page: () => WordBuilderPage()),
      ],
    );
  }
}
