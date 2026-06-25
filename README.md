# TaskFlow 🚀

A premium task management Flutter app built with Clean Architecture, BLoC state management, and a stunning dark UI that stands out.

---

## 📁 Project Structure (Clean Architecture)

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart        # App-wide constants, categories, emojis
│   └── theme/
│       └── app_theme.dart            # All colors, themes, gradients
│
├── domain/                           # PURE DART — no Flutter/external deps
│   ├── entities/
│   │   └── task_entity.dart          # Core business object
│   └── repositories/
│       └── task_repository.dart      # Abstract contract
│
├── data/                             # Implements domain contracts
│   ├── models/
│   │   └── task_model.dart           # JSON serialization + extends entity
│   ├── datasources/
│   │   └── local_datasource.dart     # SharedPreferences wrapper
│   └── repositories/
│       └── task_repository_impl.dart # Concrete repository
│
└── presentation/
    ├── bloc/
    │   ├── task_bloc.dart            # Business logic
    │   ├── task_event.dart           # User intents
    │   └── task_state.dart           # UI state snapshots
    ├── screens/
    │   ├── splash/splash_screen.dart
    │   ├── home/home_screen.dart
    │   ├── add_task/add_task_screen.dart
    │   └── task_detail/task_detail_screen.dart
    └── widgets/
        ├── task_card.dart            # Swipeable task card
        └── stats_card.dart           # Progress dashboard
```

---

## 🏛️ Architecture: Why Clean Architecture?

| Layer | Responsibility | Dependencies |
|-------|---------------|-------------|
| **Domain** | Business rules, entities | None (pure Dart) |
| **Data** | Data access, serialization | Domain |
| **Presentation** | UI, state, user interaction | Domain + BLoC |

**Why this matters:** You can swap SharedPreferences → Firebase → SQLite without touching a single line of UI code. The repository pattern is the key.

---

## 🎨 Design System

### Color Palette
| Token | Hex | Use |
|-------|-----|-----|
| `primary` | `#6C63FF` | Buttons, accents, progress |
| `accent` | `#FF6584` | Secondary highlights |
| `bgDark` | `#0A0A1A` | App background |
| `bgCard` | `#12122A` | Cards, modals |
| `priorityLow` | `#43D8A0` | Green — low urgency |
| `priorityMedium` | `#FFBE0B` | Yellow — moderate |
| `priorityHigh` | `#FF8C42` | Orange — urgent |
| `priorityCritical` | `#FF4D6D` | Red — critical |

### Typography
- **Font:** Google Fonts Poppins (auto-downloaded)
- **Weight scale:** 400 (body) → 500 (labels) → 600 (titles) → 700 (display)

---

## ✅ Features Built

### Week 3 Required
- [x] Home screen displaying a list of tasks
- [x] Add tasks (floating action button → bottom sheet)
- [x] Delete tasks (swipe left on card)
- [x] Mark tasks as complete (tap checkbox on card)
- [x] Data persistence using SharedPreferences
- [x] Custom app bar with title and action button
- [x] Icons from Flutter Icons library

### Bonus / Optional
- [x] **Splash screen** with animated logo and particles
- [x] Task detail screen with full info view
- [x] Edit existing tasks
- [x] Task categories (7 categories with emoji + gradient colors)
- [x] Priority levels (Low / Medium / High / Critical) with color coding
- [x] Due date picker with overdue detection
- [x] Filter tabs (All / Active / Done)
- [x] Progress stats card (total, active, completed, % bar)
- [x] Swipe-to-delete with Slidable
- [x] Animated task cards (staggered entry)
- [x] Empty state illustrations
- [x] Full BLoC state management
- [x] Clean Architecture (Domain / Data / Presentation)

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK 3.0+
- Android Studio or VS Code with Flutter extension
- Android emulator or physical device

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/your-username/taskflow.git
cd taskflow

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Build release APK
flutter build apk --release
```

---

## 🔥 Firebase Integration Guide

### Step 1 — Create Firebase Project

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add Project** → name it "TaskFlow"
3. Enable Google Analytics (optional)

### Step 2 — Add Android App to Firebase

1. In Firebase Console → **Project Settings** → **Add app** → Android icon
2. Enter your Android package name: `com.yourname.taskflow`
   - Find it in `android/app/build.gradle` under `applicationId`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### Step 3 — Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=your-firebase-project-id
```

This auto-generates `lib/firebase_options.dart`.

### Step 4 — Add Dependencies to pubspec.yaml

```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0          # For user authentication
  cloud_firestore: ^4.14.0        # For cloud task storage
```

### Step 5 — Initialize Firebase in main.dart

Replace the `main()` function:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // ... rest of setup
}
```

### Step 6 — Create Firestore DataSource

Create `lib/data/datasources/firestore_datasource.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _userId; // from FirebaseAuth.instance.currentUser!.uid

  FirestoreDataSource(this._userId);

  CollectionReference get _tasksRef =>
      _db.collection('users').doc(_userId).collection('tasks');

  // Real-time stream of tasks
  Stream<List<TaskModel>> tasksStream() {
    return _tasksRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskModel.fromJson(d.data() as Map<String, dynamic>))
            .toList());
  }

  Future<void> addTask(TaskModel task) async {
    await _tasksRef.doc(task.id).set(task.toJson());
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasksRef.doc(task.id).update(task.toJson());
  }

  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }
}
```

### Step 7 — Firestore Security Rules

In Firebase Console → Firestore → Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/tasks/{taskId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }
  }
}
```

### Step 8 — Update BLoC for Streams

Once using Firestore, change `TaskBloc` to use `emit.forEach()` for real-time:

```dart
on<LoadTasksEvent>((event, emit) async {
  emit(const TaskLoading());
  await emit.forEach(
    _firestoreDataSource.tasksStream(),
    onData: (tasks) => TaskLoaded(tasks: tasks, filteredTasks: tasks),
    onError: (_, __) => const TaskError('Failed to load tasks'),
  );
});
```

---

## 📦 Dependencies Explained

| Package | Purpose | Why Chosen |
|---------|---------|-----------|
| `flutter_bloc` | State management | Predictable, testable, industry standard |
| `equatable` | Value equality | Prevents unnecessary BLoC rebuilds |
| `shared_preferences` | Local key-value storage | Simple, persistent, no setup |
| `flutter_animate` | Declarative animations | Clean API, chainable effects |
| `flutter_slidable` | Swipe actions on list items | Production-ready, customizable |
| `google_fonts` | Typography | Auto-downloads fonts, 1000+ options |
| `uuid` | Unique task IDs | RFC 4122 compliant, collision-safe |
| `intl` | Date formatting | Official Dart internationalization |

---

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### What to Test
- `TaskBloc`: events → correct state transitions
- `TaskRepositoryImpl`: CRUD operations save/load correctly
- `TaskModel`: JSON serialization round-trip
- Widget tests: TaskCard renders correctly, toggle fires event

---

## 📱 Screenshots

| Splash | Home | Add Task | Detail |
|--------|------|----------|--------|
| Animated logo + particles | Stats card + filtered task list | Bottom sheet form | Full task info |

---

## 🗺️ Roadmap (future enhancements)

- [ ] Firebase Auth (Google Sign-In)
- [ ] Cloud sync via Firestore
- [ ] Push notifications for due dates
- [ ] Task subtasks / checklist
- [ ] Recurring tasks
- [ ] Widgets (home screen widget)
- [ ] iPad / tablet layout
- [ ] Dark/Light theme toggle

---

## 📄 License
MIT License — free to use and modify.
