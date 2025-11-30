import 'dart:math';

import 'package:characters/characters.dart';
import 'package:english_words/english_words.dart' as english_words;
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/data/arabic_word_pools.dart';
import 'package:klearn/model/app_state.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/widgets/side_drawer.dart';

enum WordLevel { easy, medium, hard }

class WordBuilderPage extends ConsumerStatefulWidget {
  @override
  WordBuilderPageState createState() => WordBuilderPageState();
}

class WordBuilderPageState extends ConsumerState<WordBuilderPage> {
  final Random _random = Random();
  WordLevel _currentLevel = WordLevel.easy;
  bool _showGame = false;
  String _currentWord = '';
  List<String> _possibleWords = [];
  String _secondWord = '';
  List<String> _shuffledLetters = [];
  final List<int> _selectedIndices = [];
  final List<int> _secondWordIndices = [];
  int _hintCount = 0;
  final Set<int> _hintUsedIndices = {};
  int _secondWordHintCount = 0;
  final Set<int> _secondWordHintUsedIndices = {};
  AppLanguage? _lastLanguage;
  Map<WordLevel, List<String>> _currentWordBank = {};

  String _normalizeWord(String word) {
    final chars = word.characters.toList()..sort();
    return chars.join();
  }

  List<String> _findPossibleWords(String word, AppLanguage language) {
    final normalized = _normalizeWord(word);
    final bank = _currentWordBank[_currentLevel] ?? [];
    return bank.where((w) => _normalizeWord(w) == normalized && w != word).toList();
  }

  void _prepareNewWord(AppLanguage language) {
    final bank = _currentWordBank[_currentLevel] ?? [];
    if (bank.isEmpty) return;
    final word = bank[_random.nextInt(bank.length)];
    final letters = word.characters.toList();
    if (letters.length > 1 && letters.toSet().length > 1) {
      final originalOrder = letters.join();
      do {
        letters.shuffle(_random);
      } while (letters.join() == originalOrder);
    }
    final possibleWords = _findPossibleWords(word, language);
    setState(() {
      _currentWord = word;
      _possibleWords = possibleWords;
      _secondWord = '';
      _shuffledLetters = letters;
      _selectedIndices.clear();
      _secondWordIndices.clear();
      _hintCount = 0;
      _hintUsedIndices.clear();
      _secondWordHintCount = 0;
      _secondWordHintUsedIndices.clear();
    });
  }

  void _toggleLetter(int index) {
    if (_selectedIndices.contains(index) || _secondWordIndices.contains(index)) return;
    bool shouldMoveToNext = false;
    setState(() {
      if (_isFirstWordSolved && _possibleWordsCount > 0 && !_isSecondWordSolved) {
        _secondWordIndices.add(index);
        final attempt = _secondWordIndices.map((i) => _shuffledLetters[i]).join();
        // Check if the attempt matches any possible word
        for (final word in _possibleWords) {
          if (_normalizeWord(attempt) == _normalizeWord(word) && 
              attempt.characters.length == word.characters.length) {
            _secondWord = word;
            shouldMoveToNext = true;
            break;
          }
        }
      } else if (!_isFirstWordSolved) {
        _selectedIndices.add(index);
        // Check if first word is solved
        final attempt = _selectedIndices.map((i) => _shuffledLetters[i]).join();
        if (attempt == _currentWord) {
          // If no second word needed, move to next
          if (_possibleWordsCount == 0) {
            shouldMoveToNext = true;
          }
        }
      }
    });
    
    // Auto move to next word after a delay
    if (shouldMoveToNext) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            _prepareNewWord(ref.read(languageProvider));
          }
        });
      });
    }
  }

  void _resetSelection() {
    setState(() {
      if (_isFirstWordSolved && _possibleWordsCount > 0) {
        _secondWordIndices.clear();
        _secondWord = '';
      } else {
        _selectedIndices.clear();
      }
    });
  }

  void _useHint() {
    if (_isFirstWordSolved && _possibleWordsCount > 0 && !_isSecondWordSolved) {
      // Help for second word
      if (_secondWordHintCount >= 2) return;
      final word = _possibleWords[0];
      final wordChars = word.characters.toList();
      final availableIndices = List.generate(_shuffledLetters.length, (i) => i)
          .where((i) => !_secondWordIndices.contains(i) && 
                       !_secondWordHintUsedIndices.contains(i))
          .toList();
      
      if (availableIndices.isEmpty) return;
      
      // Find which letters from the word are not yet selected
      final selectedChars = _secondWordIndices.map((i) => _shuffledLetters[i]).toList();
      final neededChars = <String>[];
      final neededCounts = <String, int>{};
      
      for (final char in wordChars) {
        neededCounts[char] = (neededCounts[char] ?? 0) + 1;
      }
      for (final char in selectedChars) {
        neededCounts[char] = (neededCounts[char] ?? 0) - 1;
      }
      neededCounts.forEach((char, count) {
        for (int i = 0; i < count; i++) {
          neededChars.add(char);
        }
      });
      
      if (neededChars.isEmpty) return;
      
      final hintCount = wordChars.length == 2 ? 1 : 2;
      final hintsToShow = neededChars.take(hintCount).toList();
      
      setState(() {
        _secondWordHintCount += hintsToShow.length;
        for (final hintChar in hintsToShow) {
          // Find the index of this letter in shuffled letters
          for (int i = 0; i < _shuffledLetters.length; i++) {
            if (_shuffledLetters[i] == hintChar && 
                !_secondWordIndices.contains(i) &&
                !_secondWordHintUsedIndices.contains(i)) {
              _secondWordIndices.add(i);
              _secondWordHintUsedIndices.add(i);
              break;
            }
          }
        }
        // Check if second word is now complete
        final attempt = _secondWordIndices.map((i) => _shuffledLetters[i]).join();
        for (final w in _possibleWords) {
          if (_normalizeWord(attempt) == _normalizeWord(w) && 
              attempt.characters.length == w.characters.length) {
            _secondWord = w;
            break;
          }
        }
      });
    } else if (!_isFirstWordSolved) {
      // Help for first word
      if (_hintCount >= 2) return;
      final wordChars = _currentWord.characters.toList();
      final selectedChars = _selectedIndices.map((i) => _shuffledLetters[i]).toList();
      final neededChars = <String>[];
      final neededCounts = <String, int>{};
      
      for (final char in wordChars) {
        neededCounts[char] = (neededCounts[char] ?? 0) + 1;
      }
      for (final char in selectedChars) {
        neededCounts[char] = (neededCounts[char] ?? 0) - 1;
      }
      neededCounts.forEach((char, count) {
        for (int i = 0; i < count; i++) {
          neededChars.add(char);
        }
      });
      
      if (neededChars.isEmpty) return;
      
      final hintCount = wordChars.length == 2 ? 1 : 2;
      final hintsToShow = neededChars.take(hintCount).toList();
      
      setState(() {
        _hintCount += hintsToShow.length;
        for (final hintChar in hintsToShow) {
          // Find the index of this letter in shuffled letters
          for (int i = 0; i < _shuffledLetters.length; i++) {
            if (_shuffledLetters[i] == hintChar && 
                !_selectedIndices.contains(i) &&
                !_hintUsedIndices.contains(i)) {
              _selectedIndices.add(i);
              _hintUsedIndices.add(i);
              break;
            }
          }
        }
      });
    }
  }

  String get _currentAttempt =>
      _selectedIndices.map((i) => _shuffledLetters[i]).join();

  String get _secondAttempt =>
      _secondWordIndices.map((i) => _shuffledLetters[i]).join();

  bool get _isFirstWordSolved => _currentAttempt == _currentWord && _currentWord.isNotEmpty;
  
  bool get _isSecondWordSolved => _secondWord.isNotEmpty && _secondAttempt == _secondWord;
  
  bool get _isSolved => _isFirstWordSolved && (_possibleWords.isEmpty || _isSecondWordSolved);
  
  int get _possibleWordsCount => _possibleWords.length;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final language = ref.read(languageProvider);
      _lastLanguage = language;
      _regenerateWordPools(language);
      _prepareNewWord(language);
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final translator = ref.tr;
    if (_lastLanguage != language) {
      _lastLanguage = language;
      _regenerateWordPools(language);
      _prepareNewWord(language);
    }
    final guessCharacters = _currentWord.characters.toList();
    final attemptCharacters = _currentAttempt.characters.toList();
    final displayGuess = guessCharacters.asMap().entries.map((entry) {
      final index = entry.key;
      return index < attemptCharacters.length ? attemptCharacters[index] : '_';
    }).join(' ');
    
    String displaySecondGuess = '';
    if (_possibleWordsCount > 0) {
      final secondWordLength = _possibleWords[0].characters.length;
      final secondAttemptChars = _secondAttempt.characters.toList();
      displaySecondGuess = List.generate(secondWordLength, (index) {
        return index < secondAttemptChars.length ? secondAttemptChars[index] : '_';
      }).join(' ');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(AppStrings.wordGameTitle)),
        actions: [
          if (_showGame)
            IconButton(
              icon: Stack(
                children: [
                  const Icon(Icons.lightbulb),
                  if ((!_isFirstWordSolved && _hintCount >= 2) ||
                      (_isFirstWordSolved && _possibleWordsCount > 0 && _secondWordHintCount >= 2))
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: ((!_isFirstWordSolved && _hintCount >= 2) ||
                          (_isFirstWordSolved && _possibleWordsCount > 0 && _secondWordHintCount >= 2))
                  ? null
                  : _useHint,
              tooltip: language == AppLanguage.arabic
                  ? 'مساعدة (${(!_isFirstWordSolved ? 2 - _hintCount : 2 - _secondWordHintCount)} متبقية)'
                  : 'Hint (${(!_isFirstWordSolved ? 2 - _hintCount : 2 - _secondWordHintCount)} left)',
            ),
        ],
      ),
      drawer: SideDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _showGame ? _buildGame(context, translator, language, displayGuess, displaySecondGuess) : _buildIntro(context, translator, language),
      ),
    );
  }

  Widget _buildIntro(
      BuildContext context, String Function(String) translator, AppLanguage language) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            translator(AppStrings.wordGameDescription),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _showGame = true;
              });
              _regenerateWordPools(ref.read(languageProvider));
              _prepareNewWord(ref.read(languageProvider));
            },
            child: Text(translator(AppStrings.wordGameStart)),
          )
        ],
      ),
    );
  }

  Widget _buildGame(BuildContext context, String Function(String) translator,
      AppLanguage language, String displayGuess, String displaySecondGuess) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          translator(AppStrings.chooseLevel),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: WordLevel.values.map((level) {
            return ChoiceChip(
              label: Text(_levelLabel(translator, level)),
              selected: _currentLevel == level,
              onSelected: (selected) {
                if (!selected) return;
                setState(() {
                  _currentLevel = level;
                });
                _prepareNewWord(language);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_possibleWordsCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      language == AppLanguage.arabic
                          ? 'هذه الحروف تنفع $_possibleWordsCount كلمة'
                          : 'These letters can make $_possibleWordsCount word${_possibleWordsCount > 1 ? 's' : ''}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Text(
                  translator(AppStrings.currentGuess),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  displayGuess,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                  textDirection:
                      language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr,
                ),
                if (_possibleWordsCount > 0 && _isFirstWordSolved) ...[
                  const SizedBox(height: 16),
                  Text(
                    language == AppLanguage.arabic ? 'الكلمة الثانية:' : 'Second word:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    displaySecondGuess,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                    textDirection:
                        language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr,
                  ),
                ],
                const SizedBox(height: 12),
                if (_isSolved)
                  Text(
                    translator(AppStrings.greatJob),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.green[700]),
                  )
                else if (_currentAttempt.isNotEmpty && !_isFirstWordSolved)
                  Text(
                    translator(AppStrings.tryAgain),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.orange[700]),
                  )
                else if (_isFirstWordSolved && _possibleWordsCount > 0 && _secondAttempt.isNotEmpty && !_isSecondWordSolved)
                  Text(
                    translator(AppStrings.tryAgain),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Colors.orange[700]),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(_shuffledLetters.length, (index) {
                final letter = _shuffledLetters[index];
                final isUsed = _selectedIndices.contains(index) || _secondWordIndices.contains(index);
                return ElevatedButton(
                  onPressed: isUsed || _isSolved ? null : () => _toggleLetter(index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isUsed ? Colors.grey[400] : null,
                    minimumSize: const Size(56, 56),
                  ),
                  child: Text(
                    letter,
                    style: const TextStyle(fontSize: 18),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _resetSelection,
                child: Text(translator(AppStrings.reset)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  _prepareNewWord(language);
                },
                child: Text(translator(AppStrings.newWord)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _levelLabel(String Function(String) translator, WordLevel level) {
    switch (level) {
      case WordLevel.easy:
        return translator(AppStrings.levelEasy);
      case WordLevel.medium:
        return translator(AppStrings.levelMedium);
      case WordLevel.hard:
        return translator(AppStrings.levelHard);
    }
  }

  void _regenerateWordPools(AppLanguage language) {
    if (language == AppLanguage.arabic) {
      _currentWordBank = {
        WordLevel.easy: _sampleArabicWords(arabicEasyWordPool),
        WordLevel.medium: _sampleArabicWords(arabicMediumWordPool),
        WordLevel.hard: _sampleArabicWords(arabicHardWordPool),
      };
    } else {
      _currentWordBank = {
        WordLevel.easy: _sampleEnglishWords(3, 4),
        WordLevel.medium: _sampleEnglishWords(5, 7),
        WordLevel.hard: _sampleEnglishWords(8, 12),
      };
    }
  }

  List<String> _sampleArabicWords(List<String> pool) {
    final unique = <String>{...pool};
    final list = unique.toList()..shuffle(_random);
    if (list.length >= 100) return list.sublist(0, 100);
    final result = <String>[];
    while (result.length < 100 && list.isNotEmpty) {
      result.add(list[result.length % list.length]);
    }
    return result;
  }

  List<String> _sampleEnglishWords(int minLen, int maxLen) {
    final filtered = english_words.nouns
        .where((word) {
          final lower = word.toLowerCase();
          final len = lower.length;
          return len >= minLen &&
              len <= maxLen &&
              RegExp(r'^[a-z]+$').hasMatch(lower);
        })
        .map((word) => word.toLowerCase())
        .toList();
    filtered.shuffle(_random);
    if (filtered.length >= 100) return filtered.sublist(0, 100);
    final result = <String>[];
    while (result.length < 100 && filtered.isNotEmpty) {
      result.add(filtered[result.length % filtered.length]);
    }
    return result;
  }
}

