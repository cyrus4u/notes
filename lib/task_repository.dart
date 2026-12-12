
import 'dart:convert';

// Provides debugPrint() for printing messages in the debug console.
import 'package:flutter/foundation.dart';

// Provides SharedPreferences for saving and loading data locally.
import 'package:shared_preferences/shared_preferences.dart';

// Imports the Task class that we want to save and load.
import 'task.dart';

// TaskRepository is responsible for loading and saving tasks.
// It separates data storage from the Cubit.
class TaskRepository {
  // Constructor receives an existing SharedPreferences object.
  // This is called dependency injection.
  TaskRepository(this._prefs);

  // Stores the SharedPreferences object so we can use it
  // whenever we need to read or write data.
  final SharedPreferences _prefs;

  // The key used to store and retrieve our task data.
  // Both loading and saving must use the same key.
  static const _key = 'tasks';

  // Loads saved tasks from SharedPreferences.
  // Returns a List<Task> containing the loaded tasks.
  List<Task> loadTasks() {
    // Read the String stored under the 'tasks' key.
    // Returns null if no data has been saved yet.
    final raw = _prefs.getString(_key);

    // Print the loaded String in the debug console.
    // Useful for checking what data is stored.
    debugPrint('LOAD -> $raw');

    // If no saved data exists, return an empty task list.
    // The method stops here because of the return statement.
    if (raw == null) return [];

    // Try to decode the saved JSON String.
    // If decoding or conversion fails, the catch block runs.
    try {
      // Convert the JSON String into a Dart list.
      // Each item in the list represents one task as a Map.
      final list = jsonDecode(raw) as List<dynamic>;

      // Go through every item in the list.
      // Convert each Map into a Task object using Task.fromJson().
      //
      // map() transforms each item.
      // toList() converts the result into a List<Task>.
      return list
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();

    } catch (_) {
      // If the saved data is corrupted or has an unexpected format,
      // return an empty list instead of crashing the app.
      //
      // The underscore means we don't need the error object.
      return [];
    }
  }

  // Saves the current list of tasks to SharedPreferences.
  //
  // Future<void> means this operation is asynchronous.
  // It doesn't return a value, but we can await its completion.
  Future<void> saveTasks(List<Task> tasks) {
    // Convert every Task object into a Map using toJson().
    //
    // map() converts each Task.
    // toList() creates a list of Maps.
    // jsonEncode() converts that list into a JSON String.
    //
    // SharedPreferences can save this String.
    final raw = jsonEncode(
      tasks.map((t) => t.toJson()).toList(),
    );

    // Print the JSON String in the debug console.
    // Useful for checking what data is being saved.
    debugPrint('SAVE -> $raw');
    // debugPrint('$_key: $raw');

    // Save the JSON String using the 'tasks' key.
    //
    // setString() returns a Future<bool>.
    // We return that Future so the caller can await the save.
    return _prefs.setString(_key, raw);
  }
}