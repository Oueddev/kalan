import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repository.dart';
import '../theme.dart';
import '../widgets/doodle_background.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _setDark(bool v) async {
    kDark.value = v;
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', v);
  }

  Future<void> _setBody(double v) async {
    kBodySize.value = v;
    final p = await SharedPreferences.getInstance();
    await p.setDouble('body', v);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DoodleBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const Text(
              'Profil',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: kMint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.person_rounded,
                      size: 30, color: kGreenDark),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Élève de 6ème',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Burkina Faso · contenu officiel restructuré',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 26),
            const _Titre('Réglages'),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerTheme.color ?? kMint,
                ),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: dark,
                    onChanged: _setDark,
                    activeColor: kGreenDark,
                    title: const Text(
                      'Mode sombre',
                      style: TextStyle(fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      'Repose les yeux le soir',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    secondary:
                        const Icon(Icons.dark_mode_outlined, color: kGreenDark),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.format_size_rounded,
                                color: kGreenDark, size: 20),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Text(
                                'Taille du texte des leçons',
                                style: TextStyle(fontSize: 14.5),
                              ),
                            ),
                            ValueListenableBuilder<double>(
                              valueListenable: kBodySize,
                              builder: (context, v, _) => Text(
                                v.round().toString(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: kGreenDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        ValueListenableBuilder<double>(
                          valueListenable: kBodySize,
                          builder: (context, v, _) => Slider(
                            value: v,
                            min: 15,
                            max: 24,
                            divisions: 9,
                            onChanged: _setBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Titre('Hors ligne'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF15261C) : kMint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off_rounded, color: kGreenDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Toutes les leçons et tous les exercices sont dans le téléphone. Kalan fonctionne sans internet, sans compte et sans consommation de données.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: dark ? const Color(0xFFCFE7DA) : kGreenDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Titre('Données'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restart_alt_rounded),
              title: const Text(
                'Réinitialiser ma progression',
                style: TextStyle(fontSize: 14),
              ),
              subtitle: const Text(
                'Efface les leçons lues et les scores',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Réinitialiser ?'),
                    content: const Text(
                      'Tes scores et tes leçons terminées seront effacés. Les cours restent en place.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Réinitialiser',
                          style: TextStyle(color: Color(0xFFC0392B)),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ProgressStore.instance.reinitialiser();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Progression réinitialisée.')),
                    );
                  }
                }
              },
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('À propos de Kalan',
                  style: TextStyle(fontSize: 14)),
              subtitle: const Text('Version 1.0.0',
                  style: TextStyle(fontSize: 11.5)),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Kalan',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    'Cours et exercices pour la 6ème au Burkina Faso. Contenu original, structures officielles du programme. Fonctionne hors ligne.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Titre extends StatelessWidget {
  final String texte;
  const _Titre(this.texte);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        texte.toUpperCase(),
        style: TextStyle(
          fontSize: 10.5,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
