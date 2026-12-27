# Mon Répertoire – Flutter (Provider + SQLite + FastAPI JWT + FR/AR)

Application de gestion de contacts structurée en couches (`models`, `services`, `providers`, `screens`, `widgets`, `theme`, `l10n`), avec double persistance (**FastAPI + SQLite + JWT** en ligne, et **SQLite local `sqflite`** hors ligne) et interface bilingue **Français / Arabe** (`fr` / `ar`).

## Arborescence

```text
demo app/
├── backend/
│   ├── main.py                # FastAPI + SQLite + JWT (HS256)
│   ├── requirements.txt
│   └── tests/test_api.py
└── demo_app/
    ├── lib/
    │   ├── main.dart
    │   ├── l10n/              # app_fr.arb, app_ar.arb, app_localizations*.dart
    │   ├── theme/app_theme.dart
    │   ├── models/contact.dart
    │   ├── providers/contacts_model.dart
    │   ├── services/
    │   │   ├── contact_repository.dart
    │   │   ├── sqlite_repository.dart
    │   │   ├── rest_repository.dart
    │   │   └── auth_service.dart
    │   ├── screens/
    │   │   ├── login_screen.dart
    │   │   ├── home_screen.dart
    │   │   ├── add_contact_screen.dart
    │   │   └── contact_detail_screen.dart
    │   └── widgets/contact_card.dart
    ├── test/
    │   ├── contact_model_test.dart
    │   └── widget_test.dart
    └── pubspec.yaml
```

## 1. Démarrer le backend FastAPI + SQLite (JWT)

Depuis `c:\Users\ghazi\Desktop\demo app` :

```bash
pip install -r backend/requirements.txt
uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000
```

La base SQLite est créée automatiquement dans `backend/contacts.db` (surchargeable via `CONTACTS_DB_PATH`).

Tests du backend :

```bash
pytest backend/tests/test_api.py -v
```

## 2. Démarrer l'application Flutter

Depuis `c:\Users\ghazi\Desktop\demo app\demo_app` :

```bash
flutter pub get
flutter gen-l10n
flutter run -d emulator-5554
```

- **Émulateur Android :** pointe par défaut vers `http://10.0.2.2:8000`.
- **Desktop / Web / iOS :** pointe par défaut vers `http://127.0.0.1:8000`.
- **Surcharge manuelle :** `flutter run --dart-define=API_BASE_URL=http://<IP>:8000`.

## 3. Signature Android pour publication (Release)

1. Générez votre keystore :
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copiez `android/key.properties.example` vers `android/key.properties` et renseignez vos mots de passe.
3. Générez le bundle signé :
   ```bash
   flutter build appbundle --release
   ```
cd "c:\Users\ghazi\Desktop\demo app\demo_app"
flutter run -d chrome
cd "C:\Users\ghazi\Desktop\demo app\demo_app"
& 'F:\flutter\bin\flutter.bat' run -d chrome