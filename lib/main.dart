import 'package:flutter/material.dart';

// Provides Flutter widgets for working with Cubit and Bloc.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notes/bloc/tasks_bloc.dart';
import 'package:notes/bloc/tasks_event.dart';
import 'package:notes/cubit/tasks_cubit.dart';
import 'package:notes/task_repository.dart';
import 'package:notes/task_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

// UI Cubit
// The entry point of the Flutter application.
// runApp() attaches MyApp to the screen and starts building the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // required before plugins
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(repository: TaskRepository(prefs)));
}

// The root widget of the application.
// StatelessWidget is used because this widget does not manage changing local state.
class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Removes the debug banner from the top-right corner.
      debugShowCheckedModeBanner: false,

      // Defines the application's Material 3 theme.
      // colorSchemeSeed generates a color scheme based on indigo.
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),

      // BlocProvider makes TasksCubit available to TasksPage
      // and its descendant widgets through the BuildContext.
      //
      // create is called when the provider needs to create the Cubit.
      // The Cubit is automatically closed when BlocProvider is removed.
      home: BlocProvider(
        create: (_) => TasksCubit(repository),
        child: const TasksPage(),
      ),
    );
  }
}

// The main screen that displays the task list.
// StatefulWidget is used because this screen manages a TextEditingController.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  // Controls the text entered into the task input field.
  // The underscore makes this variable private to this Dart file.
  final _controller = TextEditingController();

  @override
  void dispose() {
    // Releases the resources used by the controller
    // when this screen is removed from the widget tree.
    _controller.dispose();

    // Calls the parent class's dispose method.
    super.dispose();
  }

  // Reads the input text and asks TasksCubit to add a task.
  void _submit() {
    // context.read retrieves the existing TasksCubit from the provider.
    // addTask() handles the task creation and updates the state.
    context.read<TasksCubit>().addTask(_controller.text);

    // Clears the input field after submitting.
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    // BlocListener listens for state changes but does not rebuild its child.
    //
    // Here it listens for changes in duplicateAttempts.
    // When that value changes, a SnackBar is displayed.
    return BlocListener<TasksCubit, TasksState>(
      // listenWhen determines whether the listener should run.
      // It runs only when duplicateAttempts changes.
      listenWhen: (previous, current) =>
          previous.duplicateAttempts != current.duplicateAttempts,

      // listener is used for one-time side effects,
      // such as showing a SnackBar or navigating to another screen.
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          // Hides any currently visible SnackBar.
          ..hideCurrentSnackBar()
          // Displays a message when the user tries to add a duplicate task.
          ..showSnackBar(
            const SnackBar(content: Text('This task is already on your list')),
          );
      },

      // BlocListener does not rebuild the UI when the state changes.
      // It simply wraps the Scaffold and performs the listener action.
      child: Scaffold(
        // The title displayed in the AppBar.
        appBar: AppBar(title: const Text('Tasks')),

        // Column arranges its children vertically.
        body: Column(
          children: [
            // Adds space around the task input field.
            Padding(
              padding: const EdgeInsets.all(16),

              child: TextField(
                // Connects the TextField to the controller.
                controller: _controller,

                // Calls _submit when the user presses Enter on the keyboard.
                // Add a task by pressing Enter on the keyboard.
                onSubmitted: (_) => _submit(),

                decoration: InputDecoration(
                  // Hint displayed when the input field is empty.
                  hintText: 'Add a task',

                  // Adds an outline around the input field.
                  border: const OutlineInputBorder(),

                  // Adds a button inside the right side of the TextField.
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    // Tooltip shown when the user
                    // long-presses or hovers over the icon.
                    tooltip: 'Add task',

                    // Calls _submit when the add button is pressed.
                    // Add a task by pressing the + button.
                    onPressed: _submit,
                  ),
                ),
              ),
            ),

            // Expanded takes the remaining available vertical space.
            // This allows the task list to fill the rest of the screen.
            Expanded(
              // BlocBuilder listens to TasksCubit state changes
              // and rebuilds its builder when a new state is emitted.
              child: BlocBuilder<TasksCubit, TasksState>(
                builder: (context, state) {
                  // If the task list is empty, display a message.
                  if (state.tasks.isEmpty) {
                    return const Center(child: Text('No tasks yet'));
                  }

                  // ListView.builder creates list items on demand.
                  // This is efficient when displaying many tasks.
                  return ListView.builder(
                    // The number of items to display.
                    itemCount: state.tasks.length,

                    // Builds each individual task row.
                    itemBuilder: (context, index) {
                      // Gets the task at the current list position.
                      final task = state.tasks[index];

                      return ListTile(
                        // Gives each task a stable widget identity.
                        // Using the task's unique ID helps Flutter
                        // correctly identify items when the list changes.
                        key: ValueKey(task.id),

                        // Checkbox displays whether the task is completed.
                        leading: Checkbox(
                          value: task.isDone,

                          // When the checkbox changes, ask the Cubit
                          // to toggle the task's completion status.
                          //
                          // task.id identifies which task to update.
                          onChanged: (_) =>
                              context.read<TasksCubit>().toggleTask(task.id),
                        ),

                        // Displays the task title.
                        title: Text(
                          task.title,

                          // If the task is completed, draw a line
                          // through its title.
                          style: TextStyle(
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),

                        // Displays the delete button on the right.
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          // Tooltip displayed when hovering
                          //                 // or long-pressing the button.
                          tooltip: 'Remove task',

                          // Asks the Cubit to remove this task
                          // using its unique ID.
                          onPressed: () =>
                              context.read<TasksCubit>().removeTask(task.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// **********************************************************************************
// Switching the UI to Bloc

// main() is async because we must load SharedPreferences
// BEFORE the app starts, so the Bloc can read saved tasks.
// Future<void> main() async {
//   // Required before using plugins (like shared_preferences)
//   // before runApp() is called.
//   WidgetsFlutterBinding.ensureInitialized();

//   // Open the device storage once.
//   final prefs = await SharedPreferences.getInstance();

//   // Pass the repository down to the app.
//   runApp(MyApp(repository: TaskRepository(prefs)));
// }

// // The root widget of our application.
// //
// // StatelessWidget means this widget does not manage
// // its own changing state.
// class MyApp extends StatelessWidget {
//   const MyApp({super.key, required this.repository});
//   // The repository that reads and writes tasks on the device.
//   final TaskRepository repository;

//   @override
//   Widget build(BuildContext context) {
//     // MaterialApp provides the basic structure and
//     // Material Design features for our application.
//     return MaterialApp(
//       // Hide the DEBUG banner in the top-right corner.
//       debugShowCheckedModeBanner: false,

//       // Define the app's visual theme.
//       //
//       // colorSchemeSeed creates a color scheme based
//       // on indigo.
//       //
//       // useMaterial3 enables Material Design 3.
//       theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),

//       // BlocProvider makes TasksBloc available
//       // to this widget and its child widgets.
//       //
//       // create() creates a new TasksBloc instance.
//       //
//       // The underscore (_) means we don't need
//       // the BuildContext parameter in this callback.
//       //
//       // TasksPage can access this Bloc using:
//       // context.read<TasksBloc>()
//       home: BlocProvider(
//         create: (_) => TasksBloc(repository),
//         child: const TasksPage(),
//       ),
//     );
//   }
// }

// // The main screen of our task application.
// //
// // StatefulWidget is used because this screen manages
// // a TextEditingController and its lifecycle.
// class TasksPage extends StatefulWidget {
//   const TasksPage({super.key});

//   @override
//   State<TasksPage> createState() => _TasksPageState();
// }

// // This class contains the mutable state and logic
// // associated with the TasksPage widget.
// class _TasksPageState extends State<TasksPage> {
//   // Create a controller to read and control
//   // the text entered into the TextField.
//   //
//   // The underscore makes this variable private
//   // to this Dart library.
//   final _controller = TextEditingController();

//   // dispose() is called when this State object
//   // is permanently removed from the widget tree.
//   @override
//   void dispose() {
//     // Release the resources used by the controller.
//     // This helps prevent memory leaks.
//     _controller.dispose();

//     // Call the dispose() method of the parent class.
//     super.dispose();
//   }

//   // This method handles submitting a new task.
//   void _submit() {
//     // Get the text currently entered by the user.
//     final text = _controller.text;

//     // If the text contains only whitespace,
//     // stop this method and do nothing.
//     if (text.trim().isEmpty) return;

//     // Send a TaskAdded event to TasksBloc.
//     //
//     // The Bloc receives this event and runs
//     // its registered _onAdded event handler.
//     //
//     // The handler checks the title and adds
//     // the task if it is valid.
//     context.read<TasksBloc>().add(TaskAdded(text));

//     // Clear the TextField after sending the event.
//     // The user can now enter another task.
//     _controller.clear();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // BlocListener listens for changes in TasksState.
//     //
//     // It is useful for one-time actions such as
//     // showing a SnackBar or navigating to another screen.
//     //
//     // It does not rebuild its child when the state changes.
//     return BlocListener<TasksBloc, TasksState>(
//       // Listen only when duplicateAttempts changes.
//       //
//       // 'previous' is the state before the update.
//       // 'current' is the newly emitted state.
//       //
//       // If the duplicate counter increases,
//       // the listener will execute.
//       listenWhen: (previous, current) =>
//           previous.duplicateAttempts != current.duplicateAttempts,

//       // This callback runs when listenWhen returns true.
//       listener: (context, state) {
//         // Use ScaffoldMessenger to display a SnackBar.
//         //
//         // The cascade operator (..) allows us to call
//         // multiple methods on the same object.
//         ScaffoldMessenger.of(context)
//           // Hide any currently visible SnackBar.
//           ..hideCurrentSnackBar()
//           // Show a new SnackBar informing the user
//           // that the task already exists.
//           ..showSnackBar(
//             const SnackBar(content: Text('This task is already on your list')),
//           );
//       },

//       // The child is the main screen of the application.
//       child: Scaffold(
//         // Display the title in the app bar.
//         appBar: AppBar(title: const Text('Tasks')),

//         // SafeArea prevents content from being placed
//         // behind system areas such as the status bar.
//         body: SafeArea(
//           child: Column(
//             children: [
//               // Add padding around the input section.
//               Padding(
//                 padding: const EdgeInsets.all(16),

//                 // TextField allows the user to enter
//                 // the title of a new task.
//                 child: TextField(
//                   // Connect the TextField to our controller.
//                   // This allows us to read and clear its text.
//                   controller: _controller,

//                   // Show the Done action on the keyboard.
//                   textInputAction: TextInputAction.done,

//                   // When the user presses Done or Enter,
//                   // call the _submit() method.
//                   //
//                   // The underscore (_) ignores the submitted
//                   // text parameter because we read it
//                   // directly from the controller.
//                   onSubmitted: (_) => _submit(),

//                   // Customize the appearance of the TextField.
//                   decoration: InputDecoration(
//                     // Hint displayed when the field is empty.
//                     hintText: 'Add a task',

//                     // Display an outline around the input.
//                     border: const OutlineInputBorder(),

//                     // Add an icon button inside the TextField.
//                     suffixIcon: IconButton(
//                       // Display the plus icon.
//                       icon: const Icon(Icons.add),

//                       // Tooltip shown when the user
//                       // long-presses or hovers over the icon.
//                       tooltip: 'Add task',

//                       // When the button is pressed,
//                       // call the same _submit() method.
//                       onPressed: _submit,
//                     ),
//                   ),
//                 ),
//               ),

//               // Expanded takes the remaining available
//               // vertical space in the Column.
//               //
//               // TaskList displays the tasks from TasksBloc.
//               const Expanded(child: _TaskList()),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // A separate widget responsible for displaying
// // the list of tasks.
// //
// // StatelessWidget is sufficient because the task data
// // comes from TasksBloc, not from local widget state.
// class _TaskList extends StatelessWidget {
//   const _TaskList();

//   @override
//   Widget build(BuildContext context) {
//     // BlocBuilder listens to TasksBloc state changes
//     // and rebuilds its builder when the state changes.
//     //
//     // Unlike BlocListener, BlocBuilder is used
//     // to display UI based on the current state.
//     return BlocBuilder<TasksBloc, TasksState>(
//       builder: (context, state) {
//         // If the task list is empty,
//         // display a message in the center of the screen.
//         if (state.tasks.isEmpty) {
//           return const Center(child: Text('No tasks yet'));
//         }

//         // ListView.builder creates list items
//         // only when they are needed for display.
//         //
//         // This is efficient for lists that may
//         // contain many tasks.
//         return ListView.builder(
//           // The number of items in the task list.
//           itemCount: state.tasks.length,

//           // Build each task row using its index.
//           itemBuilder: (context, index) {
//             // Get the task at the current index.
//             final task = state.tasks[index];

//             // ListTile provides a convenient layout
//             // for displaying a task with leading,
//             // title, and trailing widgets.
//             return ListTile(
//               // Give each task a stable key based on its ID.
//               //
//               // This helps Flutter correctly identify
//               // list items when tasks are added or removed.
//               key: ValueKey(task.id),

//               // Display a checkbox on the left side.
//               leading: Checkbox(
//                 // The checkbox reflects the task's
//                 // current completion status.
//                 value: task.isDone,

//                 // When the checkbox is tapped,
//                 // send a TaskToggled event to TasksBloc.
//                 //
//                 // The Bloc will find the task by ID
//                 // and change its isDone value.
//                 onChanged: (_) =>
//                     context.read<TasksBloc>().add(TaskToggled(task.id)),
//               ),

//               // Display the task title.
//               title: Text(
//                 task.title,

//                 // Change the appearance of completed tasks.
//                 style: TextStyle(
//                   // If the task is completed,
//                   // draw a line through its title.
//                   //
//                   // Otherwise, use no text decoration.
//                   decoration: task.isDone ? TextDecoration.lineThrough : null,

//                   // If completed, use the theme's
//                   // outline color for a softer appearance.
//                   //
//                   // Otherwise, use the default text color.
//                   color: task.isDone
//                       ? Theme.of(context).colorScheme.outline
//                       : null,
//                 ),
//               ),

//               // Display the delete button on the right.
//               trailing: IconButton(
//                 // Show the delete icon.
//                 icon: const Icon(Icons.delete_outline),

//                 // Tooltip displayed when hovering
//                 // or long-pressing the button.
//                 tooltip: 'Remove task',

//                 // When pressed, send a TaskRemoved event.
//                 //
//                 // The Bloc will remove the task
//                 // whose ID matches task.id.
//                 onPressed: () =>
//                     context.read<TasksBloc>().add(TaskRemoved(task.id)),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
