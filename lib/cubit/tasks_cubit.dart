
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notes/task_repository.dart';
import 'package:notes/task_state.dart';
import 'package:uuid/uuid.dart';
import '../task.dart';
// Here is your same Cubit written in a more beginner-friendly style:

// TasksCubit manages the tasks in our app.
// It can add, complete, and remove tasks.
class TasksCubit extends Cubit<TasksState> {
  // Constructor of TasksCubit.
  // It receives a TaskRepository object from outside.
  TasksCubit(TaskRepository repository)
    // The colon starts the initializer list.
    // Assign the received repository to this Cubit's private field.
    : _repository = repository,

      // Call the parent Cubit constructor.
      // Cubit requires an initial state when it is created.
      //
      // Load the previously saved tasks from the repository
      // and use them to create the initial TasksState.
      super(TasksState(tasks: repository.loadTasks()));

  // Stores the repository so this Cubit can use it later
  // to save tasks or load data when needed.
  //
  // final means this field cannot be assigned a different
  // repository after the Cubit has been created.
  //
  // The underscore makes this field private to this library.
  final TaskRepository _repository;

  // Create one constant UUID generator that can be reused
  // whenever we need to generate a new task ID.
  static const Uuid _uuid = Uuid();

  // Adds a new task using the title entered by the user.
  Future<void> addTask(String title) async {
    // Remove extra spaces from the beginning and end of the title.
    final trimmed = title.trim();

    // If the title is empty, stop this method.
    // We don't want to add an empty task.
    if (trimmed.isEmpty) {
      return;
    }

    // Check whether a task with this title already exists.
    if (state.containsTitle(trimmed)) {
      // Increase the duplicate attempt counter by 1.
      final newAttempts = state.duplicateAttempts + 1;

      // Create and emit a new state.
      // Keep the existing tasks, but update the duplicate counter.
      emit(state.copyWith(duplicateAttempts: newAttempts));

      // Stop here so we don't add the duplicate task.
      return;
    }

    // Create a new Task object.
    // Generate a unique UUID version 4 for this task.
    // The task starts with isDone = false by default.

    final task = Task(id: _uuid.v4(), title: trimmed);

    // Create a new list containing all existing tasks
    // and add the new task at the end.
    // The spread operator (...) copies the existing list items.
    final newTasks = [...state.tasks, task];

    // Emit AND save.
    await _updateTasks(newTasks);
  }

  // Changes a task from completed to incomplete,
  // or from incomplete to completed.
  // The ID tells us which task the user selected.
  Future<void> toggleTask(String id) async {
    // Create an empty list for the updated tasks.
    final newTasks = <Task>[];

    // Go through every task in the current state.
    for (final task in state.tasks) {
      // Check whether this is the task we want to update.
      if (task.id == id) {
        // Create a new copy of this task.
        // ! changes true to false and false to true.
        // The original task is not modified.
        final updatedTask = task.copyWith(isDone: !task.isDone);

        // Add the updated task to our new list.
        newTasks.add(updatedTask);
      } else {
        // If this is not the selected task,
        // keep the original task unchanged.
        newTasks.add(task);
      }
    }

    // Emit AND save.
    await _updateTasks(newTasks);
  }

  // Removes a task using its ID.
  Future<void> removeTask(String id) async {
    // Create an empty list for the tasks we want to keep.
    final newTasks = <Task>[];

    // Go through every task in the current state.
    for (final task in state.tasks) {
      // If the task ID is NOT the ID we want to remove,
      // keep this task in the new list.
      if (task.id != id) {
        newTasks.add(task);
      }

      // If the IDs match, we don't add that task.
      // This means it will be removed from the new list.
    }

    // Emit AND save.
    await _updateTasks(newTasks);
  }

  /// Update the UI first (instant), then persist.
  Future<void> _updateTasks(List<Task> tasks) async {
    emit(state.copyWith(tasks: tasks));
    await _repository.saveTasks(tasks);
  }
}
// **********************************************************************************

// Advance version

// class TasksCubit extends Cubit<TasksState> {
//   // Create one constant UUID generator that can be reused
//   // whenever we need to generate a new task ID.
//   static const Uuid _uuid = Uuid();

//   // The repository reads and writes tasks on the device.
//   final TaskRepository _repository;

//   // Create the Cubit and load the saved tasks as the initial state.
//   // If nothing was saved yet, loadTasks() returns an empty list.
//   TasksCubit(TaskRepository repository)
//     : _repository = repository,
//       super(TasksState(tasks: repository.loadTasks()));

//   // Add a new task using the title entered by the user.
//   Future<void> addTask(String title) async {
//     // Remove extra spaces from the beginning and end of the title.
//     final trimmed = title.trim();

//     // If the title is empty, stop and do not add a task.
//     if (trimmed.isEmpty) return;

//     // Check whether a task with the same title already exists.
//     if (state.containsTitle(trimmed)) {
//       // Increase the duplicate attempts counter by 1.
//       // The task list did not change, so there is nothing to save.
//       emit(state.copyWith(duplicateAttempts: state.duplicateAttempts + 1));
//       return;
//     }

//     // Create a new Task object with a unique UUID v4 and the cleaned title.
//     final task = Task(id: _uuid.v4(), title: trimmed);

//     // Emit the new list and save it.
//     await _updateTasks([...state.tasks, task]);
//   }

//   // Change a task from completed to not completed, or the opposite.
//   Future<void> toggleTask(String id) async {
//     await _updateTasks([
//       // Go through every task in the current state.
//       for (final t in state.tasks)
//         // Reverse isDone for the selected task, keep the others unchanged.
//         if (t.id == id) t.copyWith(isDone: !t.isDone) else t,
//     ]);
//   }

//   // Remove a task from the list using its ID.
//   Future<void> removeTask(String id) async {
//     // Keep only tasks whose ID is different from the given ID.
//     await _updateTasks(state.tasks.where((t) => t.id != id).toList());
//   }

//   // The single place where the task list changes.
//   // 1) Update the UI first, so it feels instant.
//   // 2) Then save the list to the device.
//   Future<void> _updateTasks(List<Task> tasks) async {
//     emit(state.copyWith(tasks: tasks));
//     await _repository.saveTasks(tasks);
//   }
// }