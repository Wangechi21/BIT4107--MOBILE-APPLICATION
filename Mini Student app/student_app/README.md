# 📚 Mini Student Management App
### Week 2 Flutter Assignment

A complete cross-platform Flutter app demonstrating Login, Registration, Dashboard, SQLite local storage, and Navigation.

---

## 🗂 Project Structure

```
lib/
├── main.dart                        ← App entry point + Splash screen
├── models/
│   └── student.dart                 ← Student data model
├── services/
│   ├── database_service.dart        ← SQLite CRUD (sqflite)
│   └── auth_service.dart            ← Login/logout (SharedPreferences)
├── screens/
│   ├── login_screen.dart            ← Login UI + validation
│   ├── registration_screen.dart     ← Add / Edit student form
│   ├── dashboard_screen.dart        ← Home + student list tabs
│   └── student_detail_screen.dart   ← View / Edit / Delete student
└── utils/
    └── app_theme.dart               ← Theme, colours, helper widgets
```

---

## 🚀 Getting Started

### 1. Prerequisites
- Flutter SDK ≥ 3.0 installed
- Android Studio / VS Code with Flutter plugin
- A device or emulator

### 2. Create a new Flutter project & replace files
```bash
flutter create student_management_app
cd student_management_app
# Copy all files from this zip into the project
```

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Run the app
```bash
flutter run
```

---

## 🔐 Demo Login Credentials
| Field    | Value              |
|----------|--------------------|
| Email    | admin@school.com   |
| Password | password123        |

---

## ✅ Features Implemented

| Feature                    | Status |
|----------------------------|--------|
| Splash screen with auth check | ✅  |
| Login screen with validation  | ✅  |
| Logout with confirmation      | ✅  |
| Student registration form     | ✅  |
| Edit existing student         | ✅  |
| Delete student                | ✅  |
| Save records locally (SQLite) | ✅  |
| Search students               | ✅  |
| Dashboard with stats          | ✅  |
| Bottom navigation             | ✅  |
| Pull-to-refresh               | ✅  |
| Form validation               | ✅  |

| Networking / API sync         | ✅  |
| Reports Screen                | ✅  |

---

## 📦 Dependencies

```yaml
sqflite: ^2.3.0           # SQLite database
path: ^1.8.3              # File path helper
shared_preferences: ^2.2.2 # Persistent login session
http: ^0.14.0             # Simple HTTP client for API consumption
```

---

## 🗄 Database Schema

```sql
CREATE TABLE students (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT    NOT NULL,
  email      TEXT    NOT NULL UNIQUE,
  reg_number TEXT    NOT NULL UNIQUE,
  course     TEXT    NOT NULL,
  year       TEXT    NOT NULL
);
```

---

## 📱 Screen Flow

```
Splash Screen
    │
    ├── Not logged in ──► Login Screen ──► Dashboard
    │
    └── Already logged in ──────────────► Dashboard
                                              │
                                    ┌─────────┴────────────┐
                                  Home Tab           Students Tab
                                (stats + recent)    (search + list)
                                              │
                                        Student Detail
                                        (view/edit/delete)
                                              │
                                    Registration Screen
                                      (add / edit form)
```

---

## 💡 Key Concepts Demonstrated

- **StatefulWidget** lifecycle management
- **Navigator.push / pop** for screen routing
- **SQLite** via `sqflite` – full CRUD operations
- **SharedPreferences** for session persistence
- **Form validation** with `GlobalKey<FormState>`
- **Singleton** pattern for DatabaseService
- **Factory constructor** + `toMap/fromMap` for model serialisation
- **Async/await** throughout for non-blocking I/O
