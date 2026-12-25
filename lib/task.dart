import 'package:equatable/equatable.dart';

// Represents a single task in our task list.
// Equatable helps us compare Task objects by their values.
class Task extends Equatable {
  // Creates a Task.
  // id and title are required.
  // isDone is false by default, so a new task is not completed.
  const Task({required this.id, required this.title, this.isDone = false});

  // A unique identifier for this task.
  // We use it to identify a task when toggling or deleting it.
  final String id;

  // The text or name of the task.
  final String title;

  // Indicates whether the task has been completed.
  final bool isDone;

  // Creates a new Task with updated values.
  // We only allow isDone to be changed here.
  // If isDone is not provided, the current value is kept.
  //
  // The original Task is not modified because it is immutable.
  Task copyWith({bool? isDone}) => Task(
    id: id, // Keep the same task ID.
    title: title, // Keep the same task title.
    isDone: isDone ?? this.isDone, // Use the new value if provided.
  );

  /// Converts this task to a JSON-compatible map, e.g. for local storage.
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'isDone': isDone};

  /// Creates a task from a map produced by [toJson].
  ///
  /// [isDone] defaults to `false` if missing. A missing or wrongly typed
  /// `id` or `title` throws a [TypeError].

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    isDone: json['isDone'] as bool? ?? false,
  );

  // Equatable uses this list to compare two Task objects.
  // If their id, title, and isDone values are equal,
  // Equatable considers the objects equal.
  @override
  List<Object> get props => [id, title, isDone];
}
