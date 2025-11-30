import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/app_state.dart';

const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

class AppStrings {
  static const hello = 'hello';
  static const boardTitle = 'boardTitle';
  static const save = 'save';
  static const clear = 'clear';
  static const boardSaved = 'boardSaved';
  static const boardSaveError = 'boardSaveError';
  static const appName = 'appName';
  static const dashboard = 'dashboard';
  static const arithmetics = 'arithmetics';
  static const language = 'language';
  static const arabic = 'arabic';
  static const english = 'english';
  static const darkMode = 'darkMode';
  static const on = 'on';
  static const off = 'off';
  static const wordGame = 'wordGame';
  static const wordGameTitle = 'wordGameTitle';
  static const wordGameDescription = 'wordGameDescription';
  static const wordGameStart = 'wordGameStart';
  static const chooseLevel = 'chooseLevel';
  static const levelEasy = 'levelEasy';
  static const levelMedium = 'levelMedium';
  static const levelHard = 'levelHard';
  static const currentGuess = 'currentGuess';
  static const reset = 'reset';
  static const newWord = 'newWord';
  static const greatJob = 'greatJob';
  static const tryAgain = 'tryAgain';
  static const arithmeticsSummary = 'arithmeticsSummary';
  static const arithmeticQuestions = 'arithmeticQuestions';
  static const operationsTitle = 'operationsTitle';
  static const addition = 'addition';
  static const subtraction = 'subtraction';
  static const multiplication = 'multiplication';
  static const division = 'division';
  static const digitsLabel = 'digitsLabel';
  static const digitsValidation = 'digitsValidation';
  static const byTime = 'byTime';
  static const durationLabel = 'durationLabel';
  static const durationValidation = 'durationValidation';
  static const byQuestions = 'byQuestions';
  static const questionsLabel = 'questionsLabel';
  static const questionsValidation = 'questionsValidation';
  static const startTest = 'startTest';
  static const questionLabelShort = 'questionLabelShort';
  static const clearAction = 'clearAction';
  static const checkAction = 'checkAction';
  static const nextAction = 'nextAction';
  static const correct = 'correct';
  static const wrong = 'wrong';
  static const welcome = 'welcome';
  static const skip = 'skip';
  static const welcomeDescription = 'welcomeDescription';
}

final Map<AppLanguage, Map<String, String>> _localizedValues = {
  AppLanguage.english: {
    AppStrings.hello: 'Hello 😊',
    AppStrings.boardTitle: 'The Board',
    AppStrings.save: 'Save',
    AppStrings.clear: 'Clear',
    AppStrings.boardSaved: 'Drawing saved to your device',
    AppStrings.boardSaveError: 'Unable to save the drawing',
    AppStrings.appName: 'Kids Learning',
    AppStrings.dashboard: 'Dashboard',
    AppStrings.arithmetics: 'Arithmetics',
    AppStrings.language: 'Language',
    AppStrings.arabic: 'Arabic',
    AppStrings.english: 'English',
    AppStrings.darkMode: 'Dark mode',
    AppStrings.on: 'On',
    AppStrings.off: 'Off',
    AppStrings.wordGame: 'Word Builder',
    AppStrings.wordGameTitle: 'Build The Word',
    AppStrings.wordGameDescription:
        'Tap the letters in the right order to complete the word.',
    AppStrings.wordGameStart: 'Start the game',
    AppStrings.chooseLevel: 'Choose difficulty',
    AppStrings.levelEasy: 'Easy',
    AppStrings.levelMedium: 'Medium',
    AppStrings.levelHard: 'Hard',
    AppStrings.currentGuess: 'Current guess',
    AppStrings.reset: 'Reset',
    AppStrings.newWord: 'New word',
    AppStrings.greatJob: 'Great job! You nailed it.',
    AppStrings.tryAgain: 'Not quite, keep trying!',
    AppStrings.arithmeticsSummary: 'Arithmetics Summary',
    AppStrings.arithmeticQuestions: 'Arithmetic Questions',
    AppStrings.operationsTitle: 'Operations',
    AppStrings.addition: 'Additions',
    AppStrings.subtraction: 'Subtractions',
    AppStrings.multiplication: 'Multiplications',
    AppStrings.division: 'Divisions',
    AppStrings.digitsLabel: 'Number of digits',
    AppStrings.digitsValidation: 'Please enter digits.',
    AppStrings.byTime: 'By time',
    AppStrings.durationLabel: 'Duration (in minutes)',
    AppStrings.durationValidation: 'Please enter duration.',
    AppStrings.byQuestions: 'By questions',
    AppStrings.questionsLabel: 'Number of questions',
    AppStrings.questionsValidation: 'Please enter questions.',
    AppStrings.startTest: 'Start',
    AppStrings.questionLabelShort: 'Q',
    AppStrings.clearAction: 'Clear',
    AppStrings.checkAction: 'Check',
    AppStrings.nextAction: 'Next',
    AppStrings.correct: 'Correct',
    AppStrings.wrong: 'Wrong',
    AppStrings.welcome: 'Welcome!',
    AppStrings.skip: 'Skip',
    AppStrings.welcomeDescription: 'Learn math, build words, and draw creatively!',
  },
  AppLanguage.arabic: {
    AppStrings.hello: 'مرحبًا 😊',
    AppStrings.boardTitle: 'لوحة الكتابة',
    AppStrings.save: 'حفظ',
    AppStrings.clear: 'مسح',
    AppStrings.boardSaved: 'تم حفظ الرسم على الهاتف',
    AppStrings.boardSaveError: 'تعذر حفظ الرسم',
    AppStrings.appName: 'تعليم الأطفال',
    AppStrings.dashboard: 'الصفحة الرئيسية',
    AppStrings.arithmetics: 'العمليات الحسابية',
    AppStrings.language: 'اللغة',
    AppStrings.arabic: 'العربية',
    AppStrings.english: 'الإنجليزية',
    AppStrings.darkMode: 'الوضع الداكن',
    AppStrings.on: 'تشغيل',
    AppStrings.off: 'إيقاف',
    AppStrings.wordGame: 'لعبة الكلمات',
    AppStrings.wordGameTitle: 'ابنِ الكلمة',
    AppStrings.wordGameDescription:
        'اضغط الحروف بالترتيب الصحيح لإكمال الكلمة.',
    AppStrings.wordGameStart: 'ابدأ اللعبة',
    AppStrings.chooseLevel: 'اختر المستوى',
    AppStrings.levelEasy: 'سهل',
    AppStrings.levelMedium: 'متوسط',
    AppStrings.levelHard: 'صعب',
    AppStrings.currentGuess: 'المحاولة الحالية',
    AppStrings.reset: 'إعادة',
    AppStrings.newWord: 'كلمة جديدة',
    AppStrings.greatJob: 'أحسنت! تم الحل بنجاح.',
    AppStrings.tryAgain: 'ليست صحيحة بعد، واصل المحاولة!',
    AppStrings.arithmeticsSummary: 'ملخص العمليات الحسابية',
    AppStrings.arithmeticQuestions: 'أسئلة حسابية',
    AppStrings.operationsTitle: 'العمليات',
    AppStrings.addition: 'الجمع',
    AppStrings.subtraction: 'الطرح',
    AppStrings.multiplication: 'الضرب',
    AppStrings.division: 'القسمة',
    AppStrings.digitsLabel: 'عدد الأرقام',
    AppStrings.digitsValidation: 'من فضلك أدخل عدد الأرقام.',
    AppStrings.byTime: 'حسب الوقت',
    AppStrings.durationLabel: 'المدة (بالدقائق)',
    AppStrings.durationValidation: 'من فضلك أدخل المدة.',
    AppStrings.byQuestions: 'حسب عدد الأسئلة',
    AppStrings.questionsLabel: 'عدد الأسئلة',
    AppStrings.questionsValidation: 'من فضلك أدخل عدد الأسئلة.',
    AppStrings.startTest: 'ابدأ',
    AppStrings.questionLabelShort: 'س',
    AppStrings.clearAction: 'مسح',
    AppStrings.checkAction: 'تحقق',
    AppStrings.nextAction: 'التالي',
    AppStrings.correct: 'إجابة صحيحة',
    AppStrings.wrong: 'إجابة خاطئة',
    AppStrings.welcome: 'مرحبًا!',
    AppStrings.skip: 'تخطي',
    AppStrings.welcomeDescription: 'تعلم الحساب، ابنِ الكلمات، وارسم بإبداع!',
  },
};

String _translate(AppLanguage language, String key) =>
    _localizedValues[language]?[key] ?? key;

String localizeDigitsFor(AppLanguage language, String input) {
  if (language != AppLanguage.arabic) return input;
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    if (char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57) {
      buffer.write(_arabicDigits[int.parse(char)]);
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

extension LocalizationRef on WidgetRef {
  String tr(String key) {
    final language = watch(languageProvider);
    return _translate(language, key);
  }

  String trNow(String key) {
    final language = read(languageProvider);
    return _translate(language, key);
  }
}

String trForLanguage(AppLanguage language, String key) =>
    _translate(language, key);


