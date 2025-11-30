import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:klearn/model/app_state.dart';
import 'package:klearn/utils/localization.dart';

class SideDrawer extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSideMenu = ref.watch(sideMenuSelection);
    final currentLanguage = ref.watch(languageProvider);
    final theme = ref.watch(themeProvider);
    return Drawer(
      child: ListView(
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.transparent),
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  ref.tr(AppStrings.appName),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: Colors.black87),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          ListTile(
            selected: selectedSideMenu == 1,
            title: Text(ref.tr(AppStrings.dashboard)),
            onTap: () {
              ref.read(sideMenuSelection.notifier).state = 1;
              Get.offAndToNamed('/dashboard');
            },
          ),
          ListTile(
            selected: selectedSideMenu == 2,
            title: Text(ref.tr(AppStrings.arithmetics)),
            onTap: () {
              ref.read(sideMenuSelection.notifier).state = 2;
              Get.offAndToNamed('/arithmetics')
                  ?.then((value) => ref.read(sideMenuSelection.notifier).state = 1);
            },
          ),
          ListTile(
            selected: selectedSideMenu == 3,
            title: Text(ref.tr(AppStrings.wordGame)),
            onTap: () {
              ref.read(sideMenuSelection.notifier).state = 3;
              Get.offAndToNamed('/word-builder')?.then((value) =>
                  ref.read(sideMenuSelection.notifier).state = 1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(ref.tr(AppStrings.language)),
            onTap: () => _showLanguageSheet(context, ref, currentLanguage),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ref.tr(AppStrings.darkMode)),
                Switch(
                  value: theme == AppTheme.dark,
                  onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageSheet(
      BuildContext context, WidgetRef ref, AppLanguage currentLanguage) {
    final targetLanguage = currentLanguage == AppLanguage.english
        ? AppLanguage.arabic
        : AppLanguage.english;
    final actionLabel = targetLanguage == AppLanguage.arabic ? 'Arabic' : 'English';

    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ref.tr(AppStrings.language),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.read(languageProvider.notifier).setLanguage(targetLanguage);
                  Navigator.of(context).pop();
                },
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
