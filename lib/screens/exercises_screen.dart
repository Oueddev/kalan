import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../widgets/doodle_background.dart';
import 'chapter_exercise_screen.dart';
import 'exercise_screen.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  late Future<SubjectIndex> _future;

  @override
  void initState() {
    super.initState();
    _future = ContentRepository.index();
  }

  @override
  Widget build(BuildContext context) {
    return DoodleBackground(
      child: SafeArea(
        child: FutureBuilder<SubjectIndex>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return AnimatedBuilder(
              animation: ProgressStore.instance,
              builder: (context, _) => _corps(context, snap.data!),
            );
          },
        ),
      ),
    );
  }

  int _nbEx(Subject m) => m.parties
      .expand((p) => p.chapitres)
      .expand((c) => c.lecons)
      .fold(0, (a, l) => a + l.nbExercices);

  Widget _corps(BuildContext context, SubjectIndex idx) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final matieres = idx.matieres.where((m) => _nbEx(m) > 0).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF17201A)
                : Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Exercices',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Container(width: 34, height: 3, color: kGreenDark),
              const SizedBox(height: 6),
              Text(
                'Choisis une matiere, puis un chapitre. Le cours reste dans Cours.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (matieres.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Les exercices arrivent bientot.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...matieres.map((m) => _matiere(context, m)),
      ],
    );
  }

  Widget _matiere(BuildContext context, Subject m) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final chapitres = <List<Object>>[];
    for (final p in m.parties) {
      for (final c in p.chapitres) {
        if (c.lecons.any((l) => l.nbExercices > 0)) chapitres.add([p, c]);
      }
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xFF17201A)
            : Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
        ),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1F3A2B) : kMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SvgPicture.asset(
            'assets/icons/${m.icone}.svg',
            fit: BoxFit.contain,
          ),
        ),
        title: Text(
          m.nom,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${_nbEx(m)} exercices',
          style: const TextStyle(fontSize: 11.5),
        ),
        children: chapitres
            .map((e) => _ligne(context, m, e[0] as Part, e[1] as Chapter))
            .toList(),
      ),
    );
  }

  Widget _ligne(BuildContext context, Subject m, Part p, Chapter c) {
    final prog = ProgressStore.instance;
    final lecons = c.lecons.where((l) => l.nbExercices > 0).toList();
    final total =
        lecons.fold<int>(0, (a, l) => a + l.nbExercices);
    var bonnes = 0;
    var poses = 0;
    var fait = true;
    for (final l in lecons) {
      final s = prog.score(l.id);
      if (s < 0) {
        fait = false;
      } else {
        bonnes += s;
        poses += prog.totalQ(l.id);
      }
    }
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fait ? kGreenDark : kMint,
          shape: BoxShape.circle,
        ),
        child: fait
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : const Icon(Icons.play_arrow_rounded, size: 16, color: kGreenDark),
      ),
      title: Text(
        c.nom,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        prog.scoreChapitre(c.id) >= 0
            ? '$total exercices · chapitre ${prog.scoreChapitre(c.id)}/${prog.totalQChapitre(c.id)}'
            : (poses > 0
                ? '$total exercices · score $bonnes/$poses'
                : '$total exercices'),
        style: const TextStyle(fontSize: 11.5),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => _ouvrir(context, m, p, c, lecons),
    );
  }

  Future<void> _ouvrir(
    BuildContext context,
    Subject m,
    Part p,
    Chapter c,
    List<LessonRef> lecons,
  ) async {
    final total = lecons.fold<int>(0, (a, l) => a + l.nbExercices);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
              child: Text(
                c.nom,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bolt_rounded, color: kGreenDark),
              title: const Text(
                'Tout le chapitre',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'Session de 10 questions mélangées · $total exercices',
                style: const TextStyle(fontSize: 11),
              ),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterExerciseScreen(
                      matiere: m,
                      partie: p,
                      chapitre: c,
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 1),
            ...lecons.map(
              (l) => ListTile(
                dense: true,
                leading: const Icon(Icons.edit_note_rounded),
                title: Text(l.titre, style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(
                  '${l.nbExercices} exercices',
                  style: const TextStyle(fontSize: 11),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExerciseScreen(
                        entry: LessonEntry(m, p, c, l),
                        lessonFuture: ContentRepository.lesson(l.fichier),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
