import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import 'exercise_screen.dart';

class LessonScreen extends StatefulWidget {
  final LessonEntry entry;
  const LessonScreen({super.key, required this.entry});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late Future<Lesson> _future;

  @override
  void initState() {
    super.initState();
    _future = ContentRepository.lesson(widget.entry.lecon.fichier);
    ProgressStore.instance.ouvrir(widget.entry.lecon.fichier);
  }

  Future<void> _tailleTexte() async {
    final prefs = await SharedPreferences.getInstance();
    double v = kBodySize.value;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Taille du texte',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                'Un élève, un confort : ajuste la taille à ta vue.',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('A', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: v,
                      min: 15,
                      max: 24,
                      divisions: 9,
                      label: v.round().toString(),
                      onChanged: (n) {
                        setSheet(() => v = n);
                        kBodySize.value = n;
                      },
                    ),
                  ),
                  const Text('A', style: TextStyle(fontSize: 22)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await prefs.setDouble('body', kBodySize.value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) {
        final fait =
            ProgressStore.instance.estTerminee(widget.entry.lecon.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.entry.matiere.nom,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: fait ? 'Leçon terminée' : 'Marquer comme lue',
                onPressed: fait
                    ? null
                    : () => ProgressStore.instance
                        .marquerTerminee(widget.entry.lecon.id),
                icon: Icon(
                  fait
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  color: fait ? kGreenDark : null,
                ),
              ),
              IconButton(
                tooltip: 'Taille du texte',
                onPressed: _tailleTexte,
                icon: const Icon(Icons.text_fields_rounded),
              ),
            ],
          ),
          body: FutureBuilder<Lesson>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_rounded,
                            size: 34, color: kAmber),
                        const SizedBox(height: 12),
                        Text(
                          '${snap.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13.5, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _future = ContentRepository.lesson(
                                widget.entry.lecon.fichier);
                          }),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _corps(context, snap.data!);
            },
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: SizedBox(
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kGreenDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseScreen(
                      entry: widget.entry,
                      lessonFuture: _future,
                    ),
                  ),
                ),
                icon: const Icon(Icons.edit_note_rounded),
                label: Text(
                  'Faire les ${widget.entry.lecon.nbExercices} exercices',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _corps(BuildContext context, Lesson l) {
    return ValueListenableBuilder<double>(
      valueListenable: kBodySize,
      builder: (context, taille, _) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
          children: [
            Text(
              '${l.partie} · ${l.chapitre}',
              style: TextStyle(
                fontSize: 11.5,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.titre,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.15,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _puce('${l.dureeMin} min de lecture', Icons.schedule_rounded),
                _puce('${l.exercices.length} exercices', Icons.quiz_outlined),
              ],
            ),
            if (l.objectifs.isNotEmpty) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF15261C) : kMint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'À la fin de cette leçon, tu sauras',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: kGreenDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final o in l.objectifs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6, right: 8),
                              child: SizedBox(
                                width: 5,
                                height: 5,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: kGreenDark,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                o,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            for (final b in l.blocs) _bloc(context, b, taille),
            const SizedBox(height: 28),
            Divider(color: Theme.of(context).dividerTheme.color),
            const SizedBox(height: 10),
            Text(
              'Rédigé d’après le programme actuel du Burkina Faso. Contenu original Kalan, structure officielle du MENAPLN.',
              style: TextStyle(
                fontSize: 9,
                height: 1.5,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withOpacity(0.75),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _puce(String texte, IconData icone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? kMint,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 13, color: kGreenDark),
          const SizedBox(width: 5),
          Text(texte, style: const TextStyle(fontSize: 11.5)),
        ],
      ),
    );
  }

  Widget _bloc(BuildContext context, Block b, double taille) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final texte = (b.texte ?? '').trim();
    switch (b.type) {
      case 'titre':
        return Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Text(
            texte,
            style: TextStyle(
              fontSize: taille + 3,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.3,
              color: dark ? const Color(0xFF9FE8BF) : kGreenDark,
            ),
          ),
        );
      case 'exemple':
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: kAmber.withOpacity(dark ? 0.12 : 0.10),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            border: const Border(
              left: BorderSide(color: kAmber, width: 4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'EXEMPLE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB8791A),
                ),
              ),
              const SizedBox(height: 4),
              Text(texte, style: TextStyle(fontSize: taille, height: 1.55)),
            ],
          ),
        );
      case 'formule':
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF14231A) : kMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            texte,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: taille - 1,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case 'liste':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final it in b.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 8, right: 10),
                        child: SizedBox(
                          width: 6,
                          height: 6,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: kGreenDark,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          it,
                          style: TextStyle(fontSize: taille, height: 1.55),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case 'tableau':
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).dividerTheme.color ?? kMint,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (b.entetes.isNotEmpty)
                Container(
                  color: dark ? const Color(0xFF1B2C22) : kMint,
                  child: Row(
                    children: [
                      for (final h in b.entetes)
                        Expanded(child: _cellule(h, true, taille)),
                    ],
                  ),
                ),
              for (final r in b.lignes)
                Row(
                  children: [
                    for (final c in r) Expanded(child: _cellule(c, false, taille)),
                  ],
                ),
            ],
          ),
        );
      case 'attention':
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF15261C) : kMint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline_rounded,
                  color: kGreenDark, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texte,
                  style: TextStyle(fontSize: taille, height: 1.55),
                ),
              ),
            ],
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            texte,
            style: TextStyle(fontSize: taille, height: 1.62),
          ),
        );
    }
  }

  Widget _cellule(String t, bool entete, double taille) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? kMint,
          width: 0.5,
        ),
      ),
      child: Text(
        t,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: entete ? taille - 3.5 : taille - 2.5,
          height: 1.3,
          fontWeight: entete ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }
}
