import 'package:flutter/material.dart';

// Group 9 - Phase 2
// My Study Planner

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// One task in the list
class Task {
  String title;
  String course;
  String due;
  bool isDone;

  Task(this.title, this.course, this.due, {this.isDone = false});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // some starting tasks
  List<Task> tasks = [
    Task('Finish Flutter UI notes', 'Mobile Dev', 'Today'),
    Task('Solve 3 graph tasks', 'DSA', 'Tomorrow', isDone: true),
    Task('Review group slides', 'Group 9', 'This week'),
  ];

  final List<String> dueOptions = ['Today', 'Tomorrow', 'This week'];

  // opens the form to add a new task
  void openAddForm() {
    final titleController = TextEditingController();
    final courseController = TextEditingController();
    String due = 'Today';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // StatefulBuilder so the dropdown can change inside the sheet
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'New Task',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: courseController,
                    decoration: const InputDecoration(
                      labelText: 'Course',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: due,
                    decoration: const InputDecoration(
                      labelText: 'Due',
                      border: OutlineInputBorder(),
                    ),
                    items: dueOptions.map((option) {
                      return DropdownMenuItem(value: option, child: Text(option));
                    }).toList(),
                    onChanged: (value) {
                      setSheetState(() {
                        due = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        String title = titleController.text.trim();
                        String course = courseController.text.trim();

                        // don't add an empty task
                        if (title.isEmpty) return;
                        if (course.isEmpty) course = 'General';

                        setState(() {
                          tasks.insert(0, Task(title, course, due));
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Add'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int doneCount = tasks.where((t) => t.isDone).length;
    double progress = tasks.isEmpty ? 0 : doneCount / tasks.length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner - Phase 2')),
      body: Column(
        children: [
          // progress card
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Progress: $doneCount / ${tasks.length}'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                  ],
                ),
              ),
            ),
          ),

          // task list
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No tasks yet'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      Task task = tasks[index];

                      // swipe left to delete
                      return Dismissible(
                        key: ObjectKey(task),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          setState(() {
                            tasks.removeAt(index);
                          });
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 5,
                          ),
                          child: CheckboxListTile(
                            value: task.isDone,
                            onChanged: (value) {
                              setState(() {
                                task.isDone = value!;
                              });
                            },
                            title: Text(
                              task.title,
                              style: TextStyle(
                                decoration: task.isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text('${task.course} - ${task.due}'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}
