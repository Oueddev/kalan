import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../widgets/doodle_background.dart';
import 'search_screen.dart';
import 'subject_screen.dart';

class SubjectsScreen extends StatefulWidget {
  final String? initial;
  const SubjectsScreen({super.key, this.initial});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  late Future<SubjectIndex> _future;

  @override
  void initState() {
    super.initState();
    _future = ContentRepository.index();
    if (widget.initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final idx = await ContentRepository.index();
        final s = idx.parId(widget.initial!);
        if (s != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SubjectScreen(subject: s)),
          );
        }
      });
    }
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF17201A) : Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cours',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: dark ? Colors.white : kInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(width: 34, height: 3, color: kGreenDark),
                        const SizedBox(height: 6),
                        Text(
                          '${idx.classe} Â· Burkina Faso',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'RÃ©digÃ© dâaprÃ¨s le programme actuel du Burkina Faso.',
                          style: TextStyle(
                            fontSize: 9,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SearchScreen(index: idx)),
                    ),
                    icon: const Icon(Icons.search_rounded),
                    tooltip: 'Rechercher une leÃ§on',
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.02,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => _tuile(context, idx.matieres[i]),
              childCount: idx.matieres.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tuile(BuildContext context, Subject s) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final prog = ProgressStore.instance;
    final faites = s.parties
        .expand((p) => p.chapitres)
        .expand((c) => c.lecons)
        .where((l) => prog.estTerminee(l.id))
        .length;
    return Material(
      color: dark ? const Color(0xFF17201A) : Colors.white.withOpacity(0.94),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SubjectScreen(subject: s)),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1F3A2B) : kMint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: SvgPicture.asset(
                  'assets/icons/${s.icone}.svg',
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              Text(
                s.nom,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.nbLecons == 0
                    ? 'BientÃ´t'
                    : '$faites/${s.nbLecons} leÃ§on${s.nbLecons > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: s.nbLecons == 0 ? kAmber : kGreenDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
