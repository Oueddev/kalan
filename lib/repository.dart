import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ContenuIndisponible implements Exception {
  final String message;
  const ContenuIndisponible(this.message);
  @override
  String toString() => message;
}

class ContentRepository {
  static const String base =
      'https://raw.githubusercontent.com/ousouedraogo2-svg/kalan-content/main/';

  static Directory? _dir;
  static SubjectIndex? _memoire;

  /// Incrémenté à chaque fichier reçu : les écrans se rafraîchissent tout seuls.
  static final ValueNotifier<int> cacheChange = ValueNotifier<int>(0);

  static Future<Directory> _racine() async {
    if (_dir != null) return _dir!;
    Directory base;
    try {
      base = await getApplicationSupportDirectory();
    } catch (_) {
      base = Directory.systemTemp;
    }
    final d = Directory('${base.path}/kalan');
    if (!d.existsSync()) d.createSync(recursive: true);
    _dir = d;
    return d;
  }

  static Future<File> _fichier(String chemin) async {
    final dir = await _racine();
    final f = File('${dir.path}/$chemin');
    final parent = Directory(f.path.substring(0, f.path.lastIndexOf('/')));
    if (!parent.existsSync()) parent.createSync(recursive: true);
    return f;
  }

  static Future<bool> enCache(String chemin) async {
    try {
      final f = await _fichier(chemin);
      return f.existsSync() && f.lengthSync() > 0;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> _lireCache(String chemin) async {
    try {
      final f = await _fichier(chemin);
      if (f.existsSync() && f.lengthSync() > 0) return f.readAsString();
    } catch (_) {}
    return null;
  }

  static Future<void> _ecrireCache(String chemin, String contenu) async {
    try {
      final f = await _fichier(chemin);
      await f.writeAsString(contenu);
      cacheChange.value++;
    } catch (_) {}
  }

  static Future<String?> _telechargerTexte(String chemin) async {
    try {
      final r = await http
          .get(Uri.parse('$base$chemin'))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode == 200 && r.body.trim().isNotEmpty) {
        if (r.body.trimLeft().startsWith('<')) return null;
        return r.body;
      }
    } catch (_) {}
    return null;
  }

  static Future<SubjectIndex> index({bool rafraichir = false}) async {
    if (_memoire != null && !rafraichir) return _memoire!;
    String? brut = rafraichir ? null : await _lireCache('index.json');
    if (brut == null) {
      final distant = await _telechargerTexte('index.json');
      if (distant != null) {
        await _ecrireCache('index.json', distant);
        brut = distant;
      }
    }
    brut ??= await _lireCache('index.json');
    brut ??= await rootBundle.loadString('assets/content/index.json');
    _memoire = SubjectIndex.fromJson(jsonDecode(brut) as Map<String, dynamic>);
    return _memoire!;
  }

  /// Sommaire mis à jour en arrière-plan, sans bloquer l'affichage.
  static Future<void> rafraichirEnFond() async {
    final distant = await _telechargerTexte('index.json');
    if (distant == null) return;
    final actuel = await _lireCache('index.json');
    if (actuel == distant) return;
    await _ecrireCache('index.json', distant);
    _memoire = null;
  }

  static Future<Lesson> lesson(String chemin) async {
    String? brut = await _lireCache('lessons/$chemin');
    if (brut == null) {
      final distant = await _telechargerTexte(chemin);
      if (distant != null) {
        await _ecrireCache('lessons/$chemin', distant);
        brut = distant;
      }
    }
    if (brut == null) {
      try {
        brut = await rootBundle.loadString('assets/content/$chemin');
      } catch (_) {}
    }
    if (brut == null) {
      throw const ContenuIndisponible(
        'Cette leçon n’est pas encore sur le téléphone. Connecte-toi une fois pour la recevoir, elle restera ensuite disponible hors ligne.',
      );
    }
    return Lesson.fromJson(jsonDecode(brut) as Map<String, dynamic>);
  }

  static Future<bool> telechargerLecon(String chemin) async {
    if (await enCache('lessons/$chemin')) return true;
    final distant = await _telechargerTexte(chemin);
    if (distant == null) {
      // Une leçon du kit de secours compte comme disponible.
      try {
        await rootBundle.loadString('assets/content/$chemin');
        return true;
      } catch (_) {
        return false;
      }
    }
    await _ecrireCache('lessons/$chemin', distant);
    return true;
  }

  static Future<int> telechargerMatiere(
    Subject matiere,
    void Function(int fait, int total) progression,
  ) async {
    final lecons = <String>[];
    for (final p in matiere.parties) {
      for (final c in p.chapitres) {
        for (final l in c.lecons) {
          lecons.add(l.fichier);
        }
      }
    }
    var fait = 0;
    for (final chemin in lecons) {
      await telechargerLecon(chemin);
      fait++;
      progression(fait, lecons.length);
    }
    return fait;
  }

  static Future<void> viderCache() async {
    try {
      final dir = await _racine();
      if (dir.existsSync()) {
        dir.deleteSync(recursive: true);
      }
      _dir = null;
      _memoire = null;
      cacheChange.value++;
    } catch (_) {}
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

  int scoreChapitre(String id) => _p?.getInt('chap.score.$id') ?? -1;
  int totalQChapitre(String id) => _p?.getInt('chap.total.$id') ?? 0;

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

  Future<void> enregistrerScoreChapitre(
      String id, int bonnes, int totalQ) async {
    await _p?.setInt('chap.score.$id', bonnes);
    await _p?.setInt('chap.total.$id', totalQ);
    notifyListeners();
  }

  Future<void> reinitialiser() async {
    final keys = _p
            ?.getKeys()
            .where((k) =>
                k == 'done' ||
                k == 'last' ||
                k.startsWith('score.') ||
                k.startsWith('total.') ||
                k.startsWith('chap.'))
            .toList() ??
        <String>[];
    for (final k in keys) {
      await _p?.remove(k);
    }
    notifyListeners();
  }
}
