import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import 'lesson_screen.dart';

class SubjectScreen extends StatefulWidget {
  final Subject subject;
  const SubjectScreen({super.key, required this.subject});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  bool _enCours = false;

  int get _total => widget.subject.parties.fold(
      0,
      (s, p) =>
          s + p.chapitres.fold(0, (a, c) => a + c.lecons.length));

  Future<void> _telecharger() async {
    if (_enCours || _total == 0) return;
    setState(() => _enCours = true);
    final progression = ValueNotifier<int>(0);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Téléchargement'),
        content: ValueListenableBuilder<int>(
          valueListenable: progression,
          builder: (c, v, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${widget.subject.nom} — $v / $_total leçons'),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _total == 0 ? 0 : v / _total,
                minHeight: 6,
                backgroundColor: kMint,
                valueColor: const AlwaysStoppedAnimation<Color>(kGreenDark),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tu peux continuer à lire pendant le téléchargement.',
                style: TextStyle(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
    final recues = await ContentRepository.telechargerMatiere(
      widget.subject,
      (fait, total) => progression.value = fait,
    );
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    progression.dispose();
    setState(() => _enCours = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$recues leçons disponibles hors ligne.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
        [ProgressStore.instance, ContentRepository.cacheChange],
      ),
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(widget.subject.nom)),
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
                  child: SvgPicture.asset('assets/icons/${widget.subject.icone}.svg'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.subject.nbLecons} leçon${widget.subject.nbLecons > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.subject.parties.length} partie${widget.subject.parties.length > 1 ? 's' : ''} · 6ème',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_total > 0)
                  OutlinedButton.icon(
                    onPressed: _enCours ? null : _telecharger,
                    icon: _enCours
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_rounded, size: 16),
                    label: const Text(
                      'Hors ligne',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Rédigé d’après le programme actuel du Burkina Faso.',
              style: TextStyle(
                fontSize: 9.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (final p in widget.subject.parties) ...[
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
                      for (final l in c.lecons) _ligneLecon(context, c, l),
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
      subtitle: Row(
        children: [
          Text(
            score >= 0
                ? '${l.nbExercices} exercices · score $score/${ProgressStore.instance.totalQ(l.id)}'
                : '${l.nbExercices} exercices',
            style: const TextStyle(fontSize: 11.5),
          ),
          const SizedBox(width: 6),
          FutureBuilder<bool>(
            future: ContentRepository.enCache(l.fichier),
            builder: (context, snap) => Icon(
              snap.data == false
                  ? Icons.cloud_download_outlined
                  : Icons.offline_pin_outlined,
              size: 12,
              color: snap.data == false ? kAmber : kGreenDark,
            ),
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () {
        final entry = LessonEntry(
          widget.subject,
          widget.subject.parties.firstWhere((p) => p.chapitres.contains(c)),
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
