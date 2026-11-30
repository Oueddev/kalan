import 'dart:math';

import 'package:flutter/material.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';

class ExerciseScreen extends StatefulWidget {
  final LessonEntry entry;
  final Future<Lesson> lessonFuture;
  const ExerciseScreen({
    super.key,
    required this.entry,
    required this.lessonFuture,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  int _i = 0;
  int? _choix;
  bool _corrige = false;
  int _bonnes = 0;
  bool _fini = false;

  void _verifier(List<Exercise> ex) {
    if (_choix == null) return;
    setState(() {
      _corrige = true;
      if (_choix == ex[_i].bonne) _bonnes++;
    });
  }

  Future<void> _suivant(List<Exercise> ex) async {
    if (_i == ex.length - 1) {
      await ProgressStore.instance
          .enregistrerScore(widget.entry.lecon.id, _bonnes, ex.length);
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
      _ex = null;
      _i = 0;
      _choix = null;
      _corrige = false;
      _bonnes = 0;
      _fini = false;
    });
  }

  List<Exercise>? _ex;

  List<Exercise> _session(List<Exercise> toutes) {
    if (_ex != null) return _ex!;
    final liste = List<Exercise>.from(toutes)
      ..shuffle(Random(DateTime.now().microsecondsSinceEpoch));
    _ex = liste.take(10).toList();
    return _ex!;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Lesson>(
      future: widget.lessonFuture,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('Exercices indisponibles : ${snap.error}')),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final ex = _session(snap.data!.exercices);
        if (ex.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exercices')),
            body: const Center(child: Text('Pas encore d’exercices pour cette leçon.')),
          );
        }
        if (_fini) return _resultat(context, ex.length);
        return _question(context, ex);
      },
    );
  }

  Widget _question(BuildContext context, List<Exercise> ex) {
    final e = ex[_i];
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.entry.matiere.nom} · exercices',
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
                    value: (_i + 1) / ex.length,
                    minHeight: 6,
                    backgroundColor: dark ? const Color(0xFF223028) : kMint,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(kGreenDark),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_i + 1} / ${ex.length}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            e.question,
            style: const TextStyle(
              fontSize: 19,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          for (var k = 0; k < e.reponses.length; k++)
            _option(context, k, e),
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
                      color: _choix == e.bonne ? kGreenDark : const Color(0xFFB8791A),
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
                  ? () => _suivant(ex)
                  : (_choix == null ? null : () => _verifier(ex)),
              child: Text(
                _corrige
                    ? (_i == ex.length - 1 ? 'Voir mon score' : 'Question suivante')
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
            border: Border.all(color: bord, width: choisi || juste || faux ? 1.6 : 1),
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
                      : (choisi ? kGreenDark : (dark ? const Color(0xFF223028) : kMint)),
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
      message = 'Excellent, tu maîtrises cette leçon.';
    } else if (pct >= 50) {
      message = 'C’est acquis en partie. Relis la leçon pour consolider.';
    } else {
      message = 'À retravailler : relis la leçon puis recommence les exercices.';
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
              widget.entry.lecon.titre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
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
                child: const Text('Retour à la leçon'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
