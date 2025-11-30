import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/app_state.dart';
import 'package:klearn/utils/localization.dart';

class WelcomePage extends HookConsumerWidget {
  const WelcomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final translator = (String key) => ref.tr(key);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1A1A2E),
                    const Color(0xFF16213E),
                    const Color(0xFF0F3460),
                  ]
                : [
                    const Color(0xFFFFE5F1),
                    const Color(0xFFE8F5E9),
                    const Color(0xFFE3F2FD),
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      // Welcome text
                      Text(
                        translator(AppStrings.welcome),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.purple[700],
                          fontFamily: 'Raleway',
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        translator(AppStrings.welcomeDescription),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                          fontFamily: 'Raleway',
                        ),
                      ),
                      const SizedBox(height: 48),
                      // Feature illustrations
                      _buildFeatureCard(
                        context,
                        isDark,
                        icon: Icons.calculate,
                        title: translator(AppStrings.arithmetics),
                        description: language == AppLanguage.arabic
                            ? 'تعلم الجمع والطرح والضرب والقسمة'
                            : 'Learn addition, subtraction, multiplication & division',
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 24),
                      _buildFeatureCard(
                        context,
                        isDark,
                        icon: Icons.text_fields,
                        title: translator(AppStrings.wordGame),
                        description: language == AppLanguage.arabic
                            ? 'ابنِ الكلمات من الحروف'
                            : 'Build words from letters',
                        color: Colors.green,
                      ),
                      const SizedBox(height: 24),
                      _buildFeatureCard(
                        context,
                        isDark,
                        icon: Icons.edit,
                        title: translator(AppStrings.boardTitle),
                        description: language == AppLanguage.arabic
                            ? 'ارسم واكتب بحرية'
                            : 'Draw and write freely',
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 48),
                      // Start button
                      ElevatedButton(
                        onPressed: () => Get.offAllNamed('/dashboard'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? Colors.purple[600]
                              : Colors.purple[400],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 8,
                        ),
                        child: Text(
                          language == AppLanguage.arabic
                              ? 'ابدأ التعلم'
                              : 'Start Learning',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Raleway',
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey[800]?.withOpacity(0.5)
            : Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: color,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.grey[800],
                    fontFamily: 'Raleway',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    fontFamily: 'Raleway',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

