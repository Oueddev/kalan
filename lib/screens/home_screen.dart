import 'package:flutter/material.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../widgets/doodle_background.dart';
import 'lesson_screen.dart';
import 'subjects_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<SubjectIndex> _future;

  @override
  void initState() {
    super.initState();
    _future = ContentRepository.index();
  }

  String get _salutation {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bonjour';
    if (h < 17) return 'Bon après-midi';
    return 'Bonsoir';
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
            final idx = snap.data!;
            return AnimatedBuilder(
              animation: ProgressStore.instance,
              builder: (context, _) => _corps(context, idx),
            );
          },
        ),
      ),
    );
  }

  Widget _corps(BuildContext context, SubjectIndex idx) {
    final lecons = idx.toutesLesLecons;
    final prog = ProgressStore.instance;
    final faites = lecons.where((e) => prog.estTerminee(e.lecon.id)).length;
    final notes = lecons.where((e) => prog.score(e.lecon.id) >= 0).toList();
    final moyenne = notes.isEmpty
        ? 0
        : (notes.fold<int>(0, (s, e) {
              final t = prog.totalQ(e.lecon.id);
              if (t == 0) return s;
              return s + ((prog.score(e.lecon.id) * 100) ~/ t);
            }) /
            notes.length)
            .round();

    LessonEntry? reprise;
    final last = prog.derniere;
    if (last != null) {
      for (final e in lecons) {
        if (e.lecon.fichier == last) reprise = e;
      }
    }
    reprise ??= lecons.isNotEmpty ? lecons.first : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _salutation,
                    style: TextStyle(
                      fontSize: 13,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kalan',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: kGreenDark,
                    ),
                  ),
                  Text(
                    '${idx.classe} · Burkina Faso',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: kMint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.school_rounded, color: kGreenDark),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (reprise != null) _carteReprise(context, reprise),
        const SizedBox(height: 14),
        Row(
          children: [
            _stat('Leçons lues', '$faites', Icons.check_circle_outline_rounded),
            const SizedBox(width: 10),
            _stat('Sur ${idx.nbLecons}', '${idx.nbLecons}', Icons.menu_book_outlined),
            const SizedBox(width: 10),
            _stat('Moyenne', notes.isEmpty ? '—' : '$moyenne%', Icons.insights_rounded),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Matières',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            TextButton(
              onPressed: () => kTab.value = 1,
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: idx.matieres.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final m = idx.matieres[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubjectsScreen(initial: m.id),
                  ),
                ),
                child: Container(
                  width: 104,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).dividerTheme.color ?? kMint,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        m.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${m.nbLecons} leçon${m.nbLecons > 1 ? 's' : ''}',
                        style: const TextStyle(fontSize: 11, color: kGreenDark),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _carteReprise(BuildContext context, LessonEntry e) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LessonScreen(entry: e)),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [kGreenDark, Color(0xFF157A4F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'REPRENDRE',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB9F3D2),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              e.lecon.titre,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${e.matiere.nom} · ${e.chapitre.nom}',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFD6EFE1)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Continuer',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: kGreenDark,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded,
                          size: 16, color: kGreenDark),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${e.lecon.nbExercices} exercices',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFD6EFE1)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String valeur, IconData icone) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerTheme.color ?? kMint),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 16, color: kGreenDark),
            const SizedBox(height: 8),
            Text(
              valeur,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(label, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
