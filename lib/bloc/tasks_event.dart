
import 'package:equatable/equatable.dart';

// Base class for all task-related events.
//
// 'sealed' restricts which classes can extend this class.
// All task events will inherit from TasksEvent.
sealed class TasksEvent extends Equatable {
  // A const constructor allows subclasses to create
  // constant event objects when possible.
  const TasksEvent();

  // Equatable uses 'props' to compare objects by their values.
  //
  // The base event has no properties to compare,
  // so we return an empty list.
  //
  // Each subclass overrides this getter and provides
  // its own properties.
  @override
  List<Object> get props => [];
}

// Event representing the creation of a new task.
//
// 'final class' prevents other classes from extending
// or implementing TaskAdded outside this library.
final class TaskAdded extends TasksEvent {
  // Receives the task title and assigns it to the title property.
  const TaskAdded(this.title);

  // The title cannot be reassigned after initialization.
  final String title;

  // Equatable compares TaskAdded events using their titles.
  //
  // Two TaskAdded events with the same title are equal.
  @override
  List<Object> get props => [title];
}

// Event representing changing a task's completion status.
final class TaskToggled extends TasksEvent {
  // Receives the ID of the task that should be toggled.
  const TaskToggled(this.id);

  // A unique identifier used to find the correct task.
  // We use an ID instead of a title because titles
  // might not be unique.
  final String id;

  // Equatable compares TaskToggled events using their IDs.
  @override
  List<Object> get props => [id];
}

// Event representing removing a task from the list.
final class TaskRemoved extends TasksEvent {
  // Receives the ID of the task that should be removed.
  const TaskRemoved(this.id);

  // Identifies which task should be deleted.
  final String id;

  // Equatable compares TaskRemoved events using their IDs.
  @override
  List<Object> get props => [id];
}