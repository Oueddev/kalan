import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../widgets/doodle_background.dart';
import 'lesson_screen.dart';

class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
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

  Widget _corps(BuildContext context, SubjectIndex idx) {
    final prog = ProgressStore.instance;
    final lecons = idx.toutesLesLecons;
    final faites = lecons.where((e) => prog.estTerminee(e.lecon.id)).length;
    final notees = lecons.where((e) => prog.score(e.lecon.id) >= 0).toList();
    final moyenne = notees.isEmpty
        ? 0
        : (notees.fold<int>(0, (s, e) {
              final t = prog.totalQ(e.lecon.id);
              if (t == 0) return s;
              return s + ((prog.score(e.lecon.id) * 100) ~/ t);
            }) /
            notees.length)
            .round();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        const Text(
          'Réviser',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ta progression, matière par matière.',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF17201A) : Colors.white.withOpacity(0.94),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '$faites leçon${faites > 1 ? 's' : ''} sur ${idx.nbLecons}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    notees.isEmpty ? '— %' : '$moyenne %',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: kGreenDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: idx.nbLecons == 0 ? 0 : faites / idx.nbLecons,
                  minHeight: 8,
                  backgroundColor: dark ? const Color(0xFF223028) : kMint,
                  valueColor: const AlwaysStoppedAnimation<Color>(kGreenDark),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Progression globale · moyenne des exercices',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Par matière',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final m in idx.matieres) _ligneMatiere(context, m),
        const SizedBox(height: 18),
        const Text(
          'Derniers résultats',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (notees.isEmpty)
          Text(
            'Fais tes premiers exercices : tes scores apparaîtront ici.',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final e in notees.reversed.take(8)) _ligneScore(context, e),
      ],
    );
  }

  Widget _ligneMatiere(BuildContext context, Subject m) {
    final prog = ProgressStore.instance;
    final toutes = m.parties
        .expand((p) => p.chapitres)
        .expand((c) => c.lecons)
        .toList();
    final faites = toutes.where((l) => prog.estTerminee(l.id)).length;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ratio = toutes.isEmpty ? 0.0 : faites / toutes.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF17201A) : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: SvgPicture.asset('assets/icons/${m.icone}.svg'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.nom,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '$faites/${toutes.length}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 5,
                      backgroundColor: dark ? const Color(0xFF223028) : kMint,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(kGreenDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ligneScore(BuildContext context, LessonEntry e) {
    final prog = ProgressStore.instance;
    final s = prog.score(e.lecon.id);
    final t = prog.totalQ(e.lecon.id);
    final pct = t == 0 ? 0 : (s * 100 / t).round();
    final bon = pct >= 50;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LessonScreen(entry: e)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.lecon.titre,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e.matiere.nom,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: bon
                        ? kMint
                        : kAmber.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '$s/$t',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: bon ? kGreenDark : const Color(0xFF9A6412),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
