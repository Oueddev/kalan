class SubjectIndex {
  final String classe;
  final List<Subject> matieres;
  SubjectIndex(this.classe, this.matieres);

  factory SubjectIndex.fromJson(Map<String, dynamic> j) => SubjectIndex(
        j['classe'] as String,
        (j['matieres'] as List).map((e) => Subject.fromJson(e)).toList(),
      );

  List<LessonEntry> get toutesLesLecons {
    final out = <LessonEntry>[];
    for (final m in matieres) {
      for (final p in m.parties) {
        for (final c in p.chapitres) {
          for (final l in c.lecons) {
            out.add(LessonEntry(m, p, c, l));
          }
        }
      }
    }
    return out;
  }

  int get nbLecons => toutesLesLecons.length;

  Subject? parId(String id) {
    for (final m in matieres) {
      if (m.id == id) return m;
    }
    return null;
  }
}

class LessonEntry {
  final Subject matiere;
  final Part partie;
  final Chapter chapitre;
  final LessonRef lecon;
  LessonEntry(this.matiere, this.partie, this.chapitre, this.lecon);
}

class Subject {
  final String id, nom, icone;
  final List<Part> parties;
  Subject(this.id, this.nom, this.icone, this.parties);

  factory Subject.fromJson(Map<String, dynamic> j) => Subject(
        j['id'] as String,
        j['nom'] as String,
        j['icone'] as String,
        (j['parties'] as List).map((e) => Part.fromJson(e)).toList(),
      );

  int get nbLecons => parties.fold(
      0,
      (s, p) => s + p.chapitres.fold(0, (a, c) => a + c.lecons.length));
}

class Part {
  final String id, nom;
  final List<Chapter> chapitres;
  Part(this.id, this.nom, this.chapitres);

  factory Part.fromJson(Map<String, dynamic> j) => Part(
        j['id'] as String,
        j['nom'] as String,
        (j['chapitres'] as List).map((e) => Chapter.fromJson(e)).toList(),
      );
}

class Chapter {
  final String id, nom;
  final List<LessonRef> lecons;
  Chapter(this.id, this.nom, this.lecons);

  factory Chapter.fromJson(Map<String, dynamic> j) => Chapter(
        j['id'] as String,
        j['nom'] as String,
        (j['lecons'] as List).map((e) => LessonRef.fromJson(e)).toList(),
      );
}

class LessonRef {
  final String id, titre, fichier;
  final int nbExercices;
  LessonRef(this.id, this.titre, this.fichier, this.nbExercices);

  factory LessonRef.fromJson(Map<String, dynamic> j) => LessonRef(
        j['id'] as String,
        j['titre'] as String,
        j['fichier'] as String,
        (j['exercices'] ?? 0) as int,
      );
}

class Lesson {
  final String titre, matiere, chapitre, partie;
  final int dureeMin;
  final List<String> objectifs;
  final List<Block> blocs;
  final List<Exercise> exercices;

  Lesson(this.titre, this.matiere, this.chapitre, this.partie, this.dureeMin,
      this.objectifs, this.blocs, this.exercices);

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        (j['titre'] ?? '') as String,
        (j['matiere'] ?? '') as String,
        (j['chapitre'] ?? '') as String,
        (j['partie'] ?? '') as String,
        (j['duree_min'] ?? 20) as int,
        List<String>.from(j['objectifs'] ?? const []),
        ((j['blocs'] ?? const []) as List)
            .map((e) => Block.fromJson(e as Map<String, dynamic>))
            .toList(),
        ((j['exercices'] ?? const []) as List)
            .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Block {
  final String type;
  final String? texte;
  final List<String> items;
  final List<String> entetes;
  final List<List<String>> lignes;

  Block(this.type, this.texte, this.items, this.entetes, this.lignes);

  factory Block.fromJson(Map<String, dynamic> j) => Block(
        (j['type'] ?? 'paragraphe') as String,
        j['texte'] as String?,
        List<String>.from(j['items'] ?? const []),
        List<String>.from(j['entetes'] ?? const []),
        ((j['lignes'] ?? const []) as List)
            .map((r) => List<String>.from(r as List))
            .toList(),
      );
}

class Exercise {
  final String question;
  final List<String> reponses;
  final int bonne;
  final String correction;

  Exercise(this.question, this.reponses, this.bonne, this.correction);

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
        (j['question'] ?? '') as String,
        List<String>.from(j['reponses'] ?? const []),
        (j['bonne'] ?? 0) as int,
        (j['correction'] ?? '') as String,
      );
}
