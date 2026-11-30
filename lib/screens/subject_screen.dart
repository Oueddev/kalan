name: kalan
description: Kalan - cours, lecons et exercices hors ligne pour le Burkina Faso
publish_to: 'none'
version: 1.2.1+4

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2
  http: ^1.2.2
  path_provider: ^2.1.4
  flutter_svg: ^2.0.10+1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/img/app_icon.png"

flutter:
  uses-material-design: true
  assets:
    - assets/img/doodle.jpg
    - assets/img/app_icon.png
    - assets/icons/
    - assets/content/
    - assets/content/anglais/
    - assets/content/ecp/
    - assets/content/eps/
    - assets/content/francais/
    - assets/content/geographie/
    - assets/content/histoire/
    - assets/content/maths/c1/
    - assets/content/maths/c10/
    - assets/content/maths/c11/
    - assets/content/maths/c12/
    - assets/content/maths/c13/
    - assets/content/maths/c14/
    - assets/content/maths/c15/
    - assets/content/maths/c16/
    - assets/content/maths/c2/
    - assets/content/maths/c3/
    - assets/content/maths/c4/
    - assets/content/maths/c5/
    - assets/content/maths/c6/
    - assets/content/maths/c7/
    - assets/content/maths/c8/
    - assets/content/maths/c9/
    - assets/content/svt/
    - assets/content/technologie/
