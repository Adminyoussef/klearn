import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'child_model.dart';

enum AppLanguage { english, arabic }
enum AppTheme { light, dark }

class ChildListNotifier extends Notifier<List<ChildModel>> {
  @override
  List<ChildModel> build() {
    return [
      ChildModel(id: 1, name: 'Laasya'),
    ];
  }

  void add(ChildModel child) {
    state = [...state, child];
  }
}

class SelectedChildNotifier extends Notifier<int> {
  @override
  int build() {
    return 1;
  }
}

class SideMenuSelectionNotifier extends Notifier<int> {
  @override
  int build() {
    return 1;
  }
}

final childsListProvider = NotifierProvider<ChildListNotifier, List<ChildModel>>(() {
  return ChildListNotifier();
});

final selectedChild = NotifierProvider<SelectedChildNotifier, int>(() {
  return SelectedChildNotifier();
});

final currentChild = Provider<ChildModel>((ref) {
  final childId = ref.watch(selectedChild);
  final childs = ref.watch(childsListProvider);

  return childs.firstWhere((e) => e.id == childId);
});

final sideMenuSelection = NotifierProvider<SideMenuSelectionNotifier, int>(() {
  return SideMenuSelectionNotifier();
});

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.english;

  void setLanguage(AppLanguage language) {
    state = language;
  }

  void toggle() {
    state = state == AppLanguage.english ? AppLanguage.arabic : AppLanguage.english;
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, AppLanguage>(() => LanguageNotifier());

class ThemeNotifier extends Notifier<AppTheme> {
  @override
  AppTheme build() => AppTheme.light;

  void toggle() {
    state = state == AppTheme.light ? AppTheme.dark : AppTheme.light;
  }

  void setTheme(AppTheme theme) => state = theme;
}

final themeProvider =
    NotifierProvider<ThemeNotifier, AppTheme>(() => ThemeNotifier());
