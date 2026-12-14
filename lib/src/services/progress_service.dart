import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService extends ChangeNotifier {
  static final ProgressService instance = ProgressService._();
  ProgressService._();

  Set<int> _learnedThomuns = {};
  Set<int> _revisedThomuns = {};

  Set<int> get learnedThomuns => _learnedThomuns;
  Set<int> get revisedThomuns => _revisedThomuns;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final learned = _readIndexSet(prefs, const [
      'learned_warsh_thomuns_txt',
      'learned_warsh_thomuns',
      'learned_thomuns_txt',
      'learned_thomuns',
    ]);
    final revised = _readIndexSet(prefs, const [
      'revised_warsh_thomuns_txt',
      'revised_warsh_thomuns',
      'revised_thomuns_txt',
      'revised_thomuns',
    ]);

    _learnedThomuns = learned.value;
    _revisedThomuns = revised.value;

    if (learned.usedLegacyKey) {
      await prefs.setStringList(
        'learned_warsh_thomuns_txt',
        _learnedThomuns.map((e) => e.toString()).toList(),
      );
    }
    if (revised.usedLegacyKey) {
      await prefs.setStringList(
        'revised_warsh_thomuns_txt',
        _revisedThomuns.map((e) => e.toString()).toList(),
      );
    }
    _isLoaded = true;
    notifyListeners();
  }

  ({Set<int> value, bool usedLegacyKey}) _readIndexSet(
    SharedPreferences prefs,
    List<String> keys,
  ) {
    for (var index = 0; index < keys.length; index++) {
      final values = prefs.getStringList(keys[index]);
      if (values != null) {
        return (
          value: values
              .map(int.tryParse)
              .whereType<int>()
              .where((value) => value >= 0)
              .toSet(),
          usedLegacyKey: index != 0,
        );
      }
    }
    return (value: <int>{}, usedLegacyKey: false);
  }

  Future<void> toggleLearned(int index) async {
    if (_learnedThomuns.contains(index)) {
      _learnedThomuns.remove(index);
    } else {
      _learnedThomuns.add(index);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'learned_warsh_thomuns_txt',
      _learnedThomuns.map((e) => e.toString()).toList(),
    );
  }

  Future<void> toggleRevised(int index) async {
    if (_revisedThomuns.contains(index)) {
      _revisedThomuns.remove(index);
    } else {
      _revisedThomuns.add(index);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'revised_warsh_thomuns_txt',
      _revisedThomuns.map((e) => e.toString()).toList(),
    );
  }
}

final progressService = ProgressService.instance;
