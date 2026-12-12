# 📝 Notes: Learn Cubit and Bloc with One Example

A small Flutter task-list app built **twice** with the same UI, model, and storage: once with **Cubit** and once with **Bloc**. Because everything else is identical, you can compare the two approaches side by side and see exactly what changes.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![flutter_bloc](https://img.shields.io/badge/flutter__bloc-9.x-blueviolet)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-green)

## 📸 Screenshots

| Empty list | Tasks added | Duplicate warning |
|---|---|---|
| ![Empty](docs/screenshots/empty.png) | ![Tasks](docs/screenshots/tasks.png) | ![Duplicate](docs/screenshots/duplicate.png) |

## ✨ Features

- Add, complete (toggle), and delete tasks
- **Duplicate detection**: "Shopping", " shopping ", and "SHOPPING" count as the same task
- **Persistent storage**: tasks survive closing the app
- One-time user feedback with a SnackBar (`BlocListener`)
- Runs on Android, iOS, and Web

## 🧠 What You Will Learn

- The difference between **Cubit** (methods) and **Bloc** (events)
- Immutable state with `Equatable` and `copyWith`
- Rebuilding the UI with `BlocBuilder` vs. one-time side effects with `BlocListener`
- The **Repository pattern**: keeping storage out of your state logic
- Saving and loading data with `shared_preferences` and JSON
- Writing small, readable, scalable Flutter code

## 🆚 Cubit vs Bloc at a Glance

| | Cubit | Bloc |
|---|---|---|
| UI talks to it with | Methods: `addTask('Milk')` | Events: `add(TaskAdded('Milk'))` |
| Boilerplate | Low | Higher (event classes) |
| Debugging | `onChange` (old state → new state) | `onTransition` (event + old state → new state) |
| Event transformers (debounce, throttle) | No | Yes |
| Best for | Simple screens, forms, CRUD | Complex flows, search-as-you-type, event history |

**Rule of thumb:** start with Cubit. Move to Bloc when you need event transformers or a clear log of *what happened*.

## 🗂️ Project Structure

```
lib/
├── bloc/
│   ├── tasks_bloc.dart       # Bloc: handles events, emits states
│   └── tasks_event.dart      # Sealed event classes (TaskAdded, TaskToggled, TaskRemoved)
├── cubit/
│   └── tasks_cubit.dart      # Cubit: methods that emit states
├── task.dart                 # Task model (+ toJson / fromJson)
├── task_state.dart           # TasksState (task list + duplicate counter)
├── task_repository.dart      # Saves and loads tasks (shared_preferences)
├── main_cubit.dart           # App entry point using Cubit
└── main_bloc.dart            # App entry point using Bloc
```

## 🔀 Architecture

```
UI  →  Cubit / Bloc  →  TaskRepository  →  shared_preferences
       (state logic)    (storage logic)     (device storage)
```

- **UI** shows the state and sends user actions.
- **Cubit / Bloc** decides what the new state should be.
- **TaskRepository** knows *how* and *where* data is saved. The Cubit and the Bloc share the exact same repository.

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, Dart 3+)
- An emulator, a physical device, or Chrome

### Installation

```bash
git clone https://github.com/cyrus4u/notes.git
cd notes
flutter pub get
```

### Run the Cubit version

```bash
flutter run -t lib/main_cubit.dart
```

### Run the Bloc version

```bash
flutter run -t lib/main_bloc.dart
```

### Run on the web

```bash
flutter run -d chrome --web-port=5000 -t lib/main_cubit.dart
```

> **Why `--web-port`?** On the web, saved data belongs to the page's address *and port*. Without a fixed port, Chrome picks a new one each run and your tasks seem to disappear.

## 📖 Key Concepts, Step by Step

### 1. State is immutable

```dart
class TasksState extends Equatable {
  const TasksState({this.tasks = const [], this.duplicateAttempts = 0});

  final List<Task> tasks;
  final int duplicateAttempts;
  // ...
}
```

We never modify the list. We always create a **new** state with `copyWith`. `Equatable` lets Bloc compare states by value, so the UI only rebuilds when something really changed.

> ⚠️ Common bug: `state.tasks.add(task); emit(state);` does nothing, because it's the same object. Always emit a new list.

### 2. Cubit: call a method

```dart
// UI
context.read<TasksCubit>().addTask('Buy milk');

// Cubit
Future<void> addTask(String title) async {
  // validate, then:
  await _updateTasks([...state.tasks, task]);
}
```

### 3. Bloc: send an event

```dart
// UI
context.read<TasksBloc>().add(TaskAdded('Buy milk'));

// Bloc
on<TaskAdded>(_onAdded);
```

Events are small classes, so every user action has a name:

```dart
sealed class TasksEvent extends Equatable { /* ... */ }
final class TaskAdded extends TasksEvent { /* ... */ }
final class TaskToggled extends TasksEvent { /* ... */ }
final class TaskRemoved extends TasksEvent { /* ... */ }
```

### 4. One place to change and save

Both versions funnel every change through a single method:

```dart
Future<void> _updateTasks(List<Task> tasks) async {
  emit(state.copyWith(tasks: tasks));   // 1) update the UI instantly
  await _repository.saveTasks(tasks);   // 2) then save to the device
}
```

Because there is only one place where the list changes, you can't forget to save in just one action. (In a Bloc handler, always `emit` *before* the first `await`.)

### 5. Why `toJson` and `fromJson`?

`shared_preferences` can only store simple values like strings, so a `Task` is converted to JSON text when saving and back to a `Task` when loading:

```
List<Task> → List<Map> → JSON String → device
          toJson()    jsonEncode()
```

### 6. Why a repository?

Separating storage from state logic gives you:

- no duplicated storage code between Cubit and Bloc
- the freedom to swap `shared_preferences` for Hive, SQLite, or a backend by changing **one file**
- easy testing with a fake in-memory repository

### 7. Duplicate detection and the counter trick

Titles are normalized (trimmed, whitespace collapsed, lowercased) before comparing. When a duplicate is detected, the state's `duplicateAttempts` counter goes up. `BlocListener` watches that counter and shows a SnackBar.

Why a counter and not an error message string? Because `Equatable` considers two identical states equal, so a repeated identical error would never fire the listener a second time. An increasing number is always a new state.

## 🧪 Try It Yourself (Exercises)

1. **Filter** tasks by All / Active / Done. What changes in the Cubit? What changes in the Bloc?
2. **Search** tasks with a 300 ms debounce. This is where Bloc's event transformers shine.
3. **Swipe to delete** with `Dismissible`.
4. **Unit tests** with `bloc_test` and a fake `TaskRepository`: verify that `saveTasks` is called after `addTask`.
5. Make `TaskRepository` an `abstract class` and add a second implementation (for example in-memory).

## 🧰 Tech Stack

| Package | Purpose |
|---|---|
| [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | Cubit, Bloc, `BlocBuilder`, `BlocListener`, `BlocProvider` |
| [`equatable`](https://pub.dev/packages/equatable) | Value equality for states and events |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Local key-value storage |
| [`uuid`](https://pub.dev/packages/uuid) | Unique task IDs |

## 🔗 Resources

- [Bloc library documentation](https://bloclibrary.dev)
- [Flutter documentation](https://docs.flutter.dev)
- [Dart language tour](https://dart.dev/language)

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## 👤 Author

**Cyrus**
GitHub: [@cyrus4u](https://github.com/cyrus4u)

---

⭐ If this helped you understand Cubit and Bloc, consider giving the repo a star!
