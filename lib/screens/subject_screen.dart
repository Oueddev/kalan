import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import 'lesson_screen.dart';

class SubjectScreen extends StatelessWidget {
  final Subject subject;
  const SubjectScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProgressStore.instance,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(subject.nom)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kMint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SvgPicture.asset('assets/icons/${subject.icone}.svg'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${subject.nbLecons} leçon${subject.nbLecons > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${subject.parties.length} partie${subject.parties.length > 1 ? 's' : ''} · 6ème',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (final p in subject.parties) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: Text(
                  p.nom.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final c in p.chapitres)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).dividerTheme.color ?? kMint,
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.nom,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${c.lecons.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: kGreenDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (c.lecons.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                          child: Row(
                            children: [
                              const Icon(Icons.schedule_rounded,
                                  size: 15, color: kAmber),
                              const SizedBox(width: 6),
                              Text(
                                'Leçon en préparation',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final l in c.lecons)
                        _ligneLecon(context, c, l),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ligneLecon(BuildContext context, Chapter c, LessonRef l) {
    final fait = ProgressStore.instance.estTerminee(l.id);
    final score = ProgressStore.instance.score(l.id);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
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
        l.titre,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        score >= 0
            ? '${l.nbExercices} exercices · score $score/${ProgressStore.instance.totalQ(l.id)}'
            : '${l.nbExercices} exercices',
        style: const TextStyle(fontSize: 11.5),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () {
        final entry = LessonEntry(
          subject,
          subject.parties.firstWhere((p) => p.chapitres.contains(c)),
          c,
          l,
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LessonScreen(entry: entry)),
        );
      },
    );
  }
}
