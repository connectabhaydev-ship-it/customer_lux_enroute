# Lux Enroute — Customer app

Flutter customer app for Lux Enroute. Clean Architecture + BLoC, three flavors (development / staging / production).

```bash
cp env/.env.example env/.env.development   # and staging, production
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --flavor development -t lib/main_development.dart --dart-define-from-file=env/.env.development
```

Documentation: [docs/README.md](docs/README.md). Working rules: [docs/project/rules.md](docs/project/rules.md).
