
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notes/task.dart';
import 'package:notes/task_repository.dart';
import 'package:notes/task_state.dart';
import 'package:uuid/uuid.dart';

import 'tasks_event.dart';

// class TasksBloc extends Bloc<TasksEvent, TasksState> {
//   // Create one constant UUID generator that can be reused
//   // whenever we need to generate a new task ID.
//   static const Uuid _uuid = Uuid();

//   // The repository reads and writes tasks on the device.
//   final TaskRepository _repository;

//   // Create the Bloc and load the saved tasks as the initial state.
//   // If nothing was saved yet, loadTasks() returns an empty list.
//   TasksBloc(TaskRepository repository)
//     : _repository = repository,
//       super(TasksState(tasks: repository.loadTasks())) {
//     // Register one handler per event type.
//     on<TaskAdded>(_onAdded);
//     on<TaskToggled>(_onToggled);
//     on<TaskRemoved>(_onRemoved);
//   }

//   // Handles the event for adding a new task.
//   Future<void> _onAdded(TaskAdded event, Emitter<TasksState> emit) async {
//     // Remove extra spaces from the beginning and end of the title.
//     final trimmed = event.title.trim();

//     // Don't add empty tasks.
//     if (trimmed.isEmpty) return;

//     // Duplicate: only bump the counter so the UI can show a message.
//     // The task list did not change, so there is nothing to save.
//     if (state.containsTitle(trimmed)) {
//       emit(state.copyWith(duplicateAttempts: state.duplicateAttempts + 1));
//       return;
//     }

//     // Create a new Task with a unique UUID v4 and the cleaned title.
//     final task = Task(id: _uuid.v4(), title: trimmed);

//     // Emit the new list and save it.
//     await _updateTasks(emit, [...state.tasks, task]);
//   }

//   // Handles the event for toggling a task.
//   Future<void> _onToggled(TaskToggled event, Emitter<TasksState> emit) async {
//     final newTasks = <Task>[];

//     for (final task in state.tasks) {
//       if (task.id == event.id) {
//         // Create a copy with the opposite isDone value.
//         newTasks.add(task.copyWith(isDone: !task.isDone));
//       } else {
//         // Keep every other task unchanged.
//         newTasks.add(task);
//       }
//     }

//     // Emit the new list and save it.
//     await _updateTasks(emit, newTasks);
//   }

//   // Handles the event for removing a task.
//   Future<void> _onRemoved(TaskRemoved event, Emitter<TasksState> emit) async {
//     final newTasks = <Task>[];

//     for (final task in state.tasks) {
//       // Keep only the tasks whose ID does NOT match.
//       if (task.id != event.id) {
//         newTasks.add(task);
//       }
//     }

//     // Emit the remaining tasks and save them.
//     await _updateTasks(emit, newTasks);
//   }

//   // The single place where the task list changes.
//   // 1) Emit first, so the UI updates instantly.
//   // 2) Then save to the device.
//   Future<void> _updateTasks(Emitter<TasksState> emit, List<Task> tasks) async {
//     emit(state.copyWith(tasks: tasks));
//     await _repository.saveTasks(tasks);
//   }
// }

// **************************************************************************************
// Advance version
// TasksBloc receives task events and emits updated task states.
//
// Bloc<EventType, StateType>
// TasksEvent: Events this BLoC can receive.
// TasksState: States this BLoC can emit.


class TasksBloc extends Bloc<TasksEvent, TasksState> {
  // Create one UUID generator and reuse it for all tasks.
  //
  // 'static' means this variable belongs to the class,
  // rather than to each individual TasksBloc instance.
  //
  // 'const' creates a constant UUID generator.
  // Uuid is provided by the uuid package.
  static const Uuid _uuid = Uuid();

  // The repository reads and writes tasks on the device.
  final TaskRepository _repository;

  // Initialize the Bloc with the tasks saved on the device.
  //
  // 'super()' calls the parent Bloc constructor and sets the
  // initial state. If nothing was saved yet, loadTasks()
  // returns an empty list.
  TasksBloc(TaskRepository repository)
    : _repository = repository,
      super(TasksState(tasks: repository.loadTasks())) {
    // Register the handler for adding a task.
    // When TaskAdded is received, _onAdded executes.
    on<TaskAdded>(_onAdded);

    // Register the handler for toggling a task.
    on<TaskToggled>(_onToggled);

    // Register the handler for removing a task.
    on<TaskRemoved>(_onRemoved);
  }

  // Handles TaskAdded events.
  //
  // 'event' contains the task title.
  // 'emit' allows us to emit a new TasksState.
  Future<void> _onAdded(TaskAdded event, Emitter<TasksState> emit) async {
    // Remove whitespace from the beginning and end
    // of the task title.
    final trimmed = event.title.trim();

    // Stop if the title is empty after trimming.
    if (trimmed.isEmpty) return;

    // Check whether a task with the same title exists.
    if (state.containsTitle(trimmed)) {
      // Increase the duplicate attempt counter without changing
      // the task list. Nothing to save here, so a plain emit is fine.
      emit(state.copyWith(duplicateAttempts: state.duplicateAttempts + 1));

      // Stop so the duplicate task is not added.
      return;
    }

    // Create a new Task with a random UUID v4 as its ID
    // and the cleaned title.
    final task = Task(id: _uuid.v4(), title: trimmed);

    // Emit the new list (all existing tasks plus the new one)
    // and save it.
    await _updateTasks(emit, [...state.tasks, task]);
  }

  // Handles TaskToggled events.
  //
  // The event contains the ID of the task to toggle.
  Future<void> _onToggled(TaskToggled event, Emitter<TasksState> emit) async {
    await _updateTasks(emit, [
      // Loop through every task in the current state.
      for (final t in state.tasks)
        // If the task ID matches the event ID, create a copy
        // with the opposite completion status.
        if (t.id == event.id)
          t.copyWith(isDone: !t.isDone)
        // Otherwise, keep the task unchanged.
        else
          t,
    ]);
  }

  // Handles TaskRemoved events.
  //
  // The event contains the ID of the task to remove.
  Future<void> _onRemoved(TaskRemoved event, Emitter<TasksState> emit) async {
    await _updateTasks(
      emit,
      // Keep only tasks whose IDs do not match the event ID.
      state.tasks.where((t) => t.id != event.id).toList(),
    );
  }

  // The single place where the task list changes.
  //
  // 1) Emit first, so the UI updates instantly.
  // 2) Then save the list to the device.
  //
  // Emit must come BEFORE the await: a Bloc handler is not
  // allowed to call emit after it has completed.
  Future<void> _updateTasks(Emitter<TasksState> emit, List<Task> tasks) async {
    emit(state.copyWith(tasks: tasks));
    await _repository.saveTasks(tasks);
  }
}