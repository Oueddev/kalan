import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import 'lesson_screen.dart';

class SearchScreen extends StatefulWidget {
  final SubjectIndex index;
  const SearchScreen({super.key, required this.index});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final resultats = widget.index.toutesLesLecons.where((e) {
      if (q.isEmpty) return false;
      return e.lecon.titre.toLowerCase().contains(q) ||
          e.chapitre.nom.toLowerCase().contains(q) ||
          e.matiere.nom.toLowerCase().contains(q) ||
          e.partie.nom.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: 'Une leçon, un chapitre, une matière',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? Center(
                    child: Text(
                      'Tape un mot pour trouver une leçon.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : resultats.isEmpty
                    ? Center(
                        child: Text(
                          'Aucune leçon ne correspond.',
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: resultats.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final e = resultats[i];
                          return ListTile(
                            tileColor: Theme.of(context).colorScheme.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            leading: Icon(
                              iconPourMatiere(e.matiere.id),
                              color: kGreenDark,
                            ),
                            title: Text(
                              e.lecon.titre,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${e.matiere.nom} · ${e.chapitre.nom}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LessonScreen(entry: e),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
