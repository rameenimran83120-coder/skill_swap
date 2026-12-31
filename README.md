# Skill Swap – v12 source package

## Run in VS Code
1. Extract this ZIP.
2. Open the folder that contains `pubspec.yaml` (the project root) in VS Code.
3. Run:

```bash
flutter clean
flutter pub get
flutter analyze
flutter run
```

## Settings/database methods
`lib/screens/settings_screen.dart` calls `DatabaseHelper.changePassword`,
`DatabaseHelper.setRecoveryAnswer`, and `DatabaseHelper.deleteAccount`.
All three public methods are implemented in `lib/database/database_helper.dart`.

If VS Code still shows stale diagnostics after opening this project, run
**Dart: Restart Analysis Server** from the Command Palette, then run
`flutter analyze` again.
