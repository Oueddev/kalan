import 'dart:convert';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ContentRepository {
  static SubjectIndex? _cache;

  static Future<SubjectIndex> index() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/content/index.json');
    _cache = SubjectIndex.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _cache!;
  }

  static Future<Lesson> lesson(String path) async {
    final raw = await rootBundle.loadString('assets/content/$path');
    return Lesson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class ProgressStore with ChangeNotifier {
  static SharedPreferences? _p;
  static final ProgressStore instance = ProgressStore._();
  ProgressStore._();

  static Future<void> init() async {
    _p ??= await SharedPreferences.getInstance();
  }

  Set<String> get terminees =>
      (_p?.getStringList('done') ?? const <String>[]).toSet();

  bool estTerminee(String id) => terminees.contains(id);

  int score(String id) => _p?.getInt('score.$id') ?? -1;
  int totalQ(String id) => _p?.getInt('total.$id') ?? 0;

  String? get derniere => _p?.getString('last');

  Future<void> ouvrir(String fichier) async {
    await _p?.setString('last', fichier);
    notifyListeners();
  }

  Future<void> marquerTerminee(String id) async {
    final d = terminees..add(id);
    await _p?.setStringList('done', d.toList());
    notifyListeners();
  }

  Future<void> enregistrerScore(String id, int bonnes, int totalQ) async {
    await _p?.setInt('score.$id', bonnes);
    await _p?.setInt('total.$id', totalQ);
    if (bonnes >= (totalQ / 2).ceil()) {
      final d = terminees..add(id);
      await _p?.setStringList('done', d.toList());
    }
    notifyListeners();
  }

  Future<void> reinitialiser() async {
    final keys = _p
            ?.getKeys()
            .where((k) =>
                k == 'done' ||
                k == 'last' ||
                k.startsWith('score.') ||
                k.startsWith('total.'))
            .toList() ??
        <String>[];
    for (final k in keys) {
      await _p?.remove(k);
    }
    notifyListeners();
  }
}
