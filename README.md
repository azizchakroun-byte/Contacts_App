# Contacts Full-Stack App — 100-Point Rubric Complete (FastAPI + JWT + sqflite + Provider + FR/AR)

## Included Rubric Features (100 pts)
1. Dart `Contact` model (`lib/models/contact.dart`)
2. Flutter project `contacts_app` (`mobile/pubspec.yaml`)
3. Visual theme & RTL/LTR support (`lib/main.dart`)
4. Layered folder skeleton (`models/`, `database/`, `services/`, `repositories/`, `providers/`, `widgets/`, `screens/`)
5. Dedicated `ContactCard` widget (`lib/widgets/contact_card.dart`)
6. `HomeScreen` with `Scaffold` and `FloatingActionButton` (`lib/screens/home_screen.dart`)
7. Interactive `HomeScreen` with search filter, refresh, edit, delete, and logout
8. Validated `AddContactScreen` with `Form` and `TextFormField` validators
9. Connected list, add/edit form, and `ContactDetailScreen`
10. Layered model + `ContactRepository` + `LocalDatabase` + `ApiService`
11. Interactive contact list with search, detail view, edit, and delete
12. Local `sqflite` persistence (`lib/database/local_database.dart`) with offline fallback/cache
13. FastAPI backend integration (`lib/services/api_service.dart` + `backend/main.py`)
14. `ContactProvider` state management for main screen
15. Unit and widget tests (`test/widget_test.dart`)
16. Bilingual **FR–AR** support with RTL/LTR `Directionality` (`lib/providers/locale_provider.dart`)
17. JWT authentication (`POST /signup`, `POST /login`, protected `/contacts` routes)
18. Release signing guide & keystore template (`mobile/android/SIGNING_INSTRUCTIONS.md`, `mobile/android/key.properties.example`)

## Quick Start
1. Backend (`backend`):
   ```powershell
   cd backend
   python -m venv venv
   .\venv\Scripts\python.exe -m pip install -r requirements.txt
   .\venv\Scripts\python.exe main.py
   ```
2. Flutter (`mobile`):
   ```powershell
   cd mobile
   flutter create .
   flutter pub get
   flutter test
   flutter run
   ```
