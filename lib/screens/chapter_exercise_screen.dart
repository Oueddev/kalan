import 'dart:math';

import 'package:flutter/material.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';

/// Session d'exercices sur un chapitre entier : les questions de toutes
/// les leçons du chapitre sont mélangées, puis dix sont tirées.
class ChapterExerciseScreen extends StatefulWidget {
  final Subject matiere;
  final Part partie;
  final Chapter chapitre;

  const ChapterExerciseScreen({
    super.key,
    required this.matiere,
    required this.partie,
    required this.chapitre,
  });

  @override
  State<ChapterExerciseScreen> createState() => _ChapterExerciseScreenState();
}

class _Question {
  final Exercise exercice;
  final LessonRef lecon;
  const _Question(this.exercice, this.lecon);
}

class _ChapterExerciseScreenState extends State<ChapterExerciseScreen> {
  final Random _hasard = Random();
  List<_Question>? _questions;
  String? _erreur;
  int _i = 0;
  int? _choix;
  bool _corrige = false;
  int _bonnes = 0;
  bool _fini = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final pool = <_Question>[];
    for (final l in widget.chapitre.lecons) {
      if (l.nbExercices == 0) continue;
      try {
        final lesson = await ContentRepository.lesson(l.fichier);
        for (final e in lesson.exercices) {
          if (e.reponses.length >= 2) pool.add(_Question(e, l));
        }
      } catch (_) {
        // Une leçon non téléchargée ne bloque pas la session.
      }
    }
    if (!mounted) return;
    if (pool.isEmpty) {
      setState(() => _erreur =
          'Aucun exercice disponible pour ce chapitre. Ouvre une leçon avec une connexion, puis reviens.');
      return;
    }
    pool.shuffle(_hasard);
    setState(() => _questions = pool.take(10).toList());
  }

  void _verifier() {
    final qs = _questions;
    if (qs == null || _choix == null) return;
    setState(() {
      _corrige = true;
      if (_choix == qs[_i].exercice.bonne) _bonnes++;
    });
  }

  Future<void> _suivant() async {
    final qs = _questions!;
    if (_i == qs.length - 1) {
      await ProgressStore.instance
          .enregistrerScoreChapitre(widget.chapitre.id, _bonnes, qs.length);
      if (!mounted) return;
      setState(() => _fini = true);
    } else {
      setState(() {
        _i++;
        _choix = null;
        _corrige = false;
      });
    }
  }

  void _recommencer() {
    setState(() {
      _questions = null;
      _erreur = null;
      _i = 0;
      _choix = null;
      _corrige = false;
      _bonnes = 0;
      _fini = false;
    });
    _charger();
  }

  @override
  Widget build(BuildContext context) {
    if (_erreur != null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.chapitre.nom)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inbox_rounded, size: 42, color: kGreenDark),
              const SizedBox(height: 12),
              Text(
                _erreur!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }
    if (_questions == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.chapitre.nom)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_fini) return _resultat(context, _questions!.length);
    return _question(context, _questions!);
  }

  Widget _question(BuildContext context, List<_Question> qs) {
    final q = qs[_i];
    final e = q.exercice;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.chapitre.nom,
          style: const TextStyle(fontSize: 14.5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_i + 1) / qs.length,
                    minHeight: 6,
                    backgroundColor: dark ? const Color(0xFF223028) : kMint,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(kGreenDark),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_i + 1} / ${qs.length}',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            q.lecon.titre,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            e.question,
            style: const TextStyle(
              fontSize: 19,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          for (var k = 0; k < e.reponses.length; k++) _option(context, k, e),
          if (_corrige) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF15261C) : kMint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _choix == e.bonne ? 'Bonne réponse' : 'À revoir',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: _choix == e.bonne
                          ? kGreenDark
                          : const Color(0xFFB8791A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    e.correction,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kGreenDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                disabledBackgroundColor:
                    dark ? const Color(0xFF223028) : const Color(0xFFD9D7CE),
              ),
              onPressed: _corrige
                  ? _suivant
                  : (_choix == null ? null : _verifier),
              child: Text(
                _corrige
                    ? (_i == qs.length - 1
                        ? 'Voir mon score'
                        : 'Question suivante')
                    : 'Vérifier',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, int k, Exercise e) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final choisi = _choix == k;
    final juste = _corrige && k == e.bonne;
    final faux = _corrige && choisi && k != e.bonne;
    Color bord = Theme.of(context).dividerTheme.color ?? kMint;
    Color fond = Theme.of(context).colorScheme.surface;
    if (juste) {
      bord = kGreenDark;
      fond = kGreenDark.withOpacity(dark ? 0.22 : 0.10);
    } else if (faux) {
      bord = const Color(0xFFC0392B);
      fond = const Color(0xFFC0392B).withOpacity(dark ? 0.18 : 0.08);
    } else if (choisi) {
      bord = kGreenDark;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _corrige ? null : () => setState(() => _choix = k),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: fond,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: bord, width: choisi || juste || faux ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: juste
                      ? kGreenDark
                      : (choisi
                          ? kGreenDark
                          : (dark ? const Color(0xFF223028) : kMint)),
                ),
                child: Text(
                  String.fromCharCode(65 + k),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: (choisi || juste) ? Colors.white : kGreenDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  e.reponses[k],
                  style: const TextStyle(fontSize: 14.5, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultat(BuildContext context, int total) {
    final pct = (_bonnes * 100 / total).round();
    final String message;
    if (pct >= 80) {
      message = 'Excellent, ce chapitre est maîtrisé.';
    } else if (pct >= 50) {
      message = 'C\'est acquis en partie. Revois les leçons du chapitre.';
    } else {
      message = 'À retravailler : relis le chapitre puis recommence.';
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 150,
              height: 150,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF15261C)
                    : kMint,
                border: Border.all(color: kGreenDark, width: 6),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_bonnes/$total',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: kGreenDark,
                    ),
                  ),
                  Text(
                    '$pct %',
                    style: const TextStyle(fontSize: 14, color: kGreenDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              widget.chapitre.nom,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kGreenDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                onPressed: _recommencer,
                child: const Text(
                  'Recommencer',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour aux exercices'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
