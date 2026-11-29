# Kalan

Application de cours et d'exercices pour la 6ème au Burkina Faso, hors ligne.

- 9 matières, 10 leçons, 50 exercices corrigés au lancement
- contenu structuré en JSON, une leçon sous 10 Ko
- progression locale (SharedPreferences), sans compte ni réseau
- charte : vert #0B5D3B, ambre #F2A93B, fond craie #F7F6F1, fond doodle à 8 %

## Compilation

Le workflow `build-apk` génère `kalan-1.0.0.apk` à chaque poussée sur `main`
et le publie à la racine du dépôt.

## Structure

- `lib/screens` : accueil, cours, matière, lecteur, exercices, révision, profil
- `assets/content/index.json` : sommaire
- `assets/content/<matière>/<chapitre>/l1.json` : leçons
