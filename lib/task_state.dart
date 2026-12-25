import 'package:equatable/equatable.dart';
import 'task.dart';

// Represents the complete state of our task list.
//
// The state contains the tasks and the number of duplicate
// task attempts made by the user.
class TasksState extends Equatable {
  // Creates a TasksState.
  //
  // By default:
  // - The task list is empty.
  // - The duplicate attempt counter is zero.
  const TasksState({this.tasks = const [], this.duplicateAttempts = 0});

  // The list of tasks currently stored in the state.
  // The list is empty when the app starts.
  final List<Task> tasks;

  // Increments each time the user tries to add a duplicate task.
  // The UI can listen to this value and show a message.
  final int duplicateAttempts;

  // Checks whether the task list already contains a task
  // with the same title.
  bool containsTitle(String title) {
    // Normalize the title before comparing it.
    // This makes the comparison ignore extra spaces and capitalization.
    final normalized = _normalize(title);

    // Check whether at least one task has the same normalized title.
    // any() returns true as soon as it finds a matching task.
    return tasks.any((t) => _normalize(t.title) == normalized);
  }

  // Converts a title into a consistent format for comparison.
  //
  // Example:
  // "  Buy   Milk  " becomes "buy milk"
  //
  // trim() removes spaces at the beginning and end.
  // replaceAll() changes multiple whitespace characters into one space.
  // toLowerCase() makes the comparison case-insensitive.
  static String _normalize(String s) =>
      s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  // Creates a new TasksState with updated values.
  //
  // Any value not provided keeps its current value.
  // This helps us update only part of the state without
  // losing the other information.
  TasksState copyWith({List<Task>? tasks, int? duplicateAttempts}) {
    return TasksState(
      // Use the new task list if provided; otherwise keep the current one.
      tasks: tasks ?? this.tasks,

      // Use the new counter if provided; otherwise keep the current one.
      duplicateAttempts: duplicateAttempts ?? this.duplicateAttempts,
    );
  }

  // Equatable uses these properties to compare two TasksState objects.
  // If both the task list and counter are equal, the states are equal.
  @override
  List<Object> get props => [tasks, duplicateAttempts];
}
