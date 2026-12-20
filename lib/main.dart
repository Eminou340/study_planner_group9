import 'package:flutter/material.dart';

// Group 9 - Phase 3
// 26502/2024, 26398/2024, 27133/2024

void main() {
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PlannerScreen(),
    );
  }
}

class StudyGoal {
  StudyGoal({
    required this.title,
    required this.course,
    required this.hours,
    this.done = false,
  });

  final String title;
  final String course;
  final int hours;
  bool done;
}

// Reusable card for the top statistics row
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final List<StudyGoal> _goals = [
    StudyGoal(title: 'Mobile App Development', course: 'CS301', hours: 4),
    StudyGoal(title: 'Database Systems', course: 'CS304', hours: 3, done: true),
    StudyGoal(title: 'Software Engineering', course: 'CS309', hours: 2),
  ];

  // Logic getters required for Phase 3
  int get totalHours => _goals.fold(0, (sum, goal) => sum + goal.hours);

  int get completedCount => _goals.where((goal) => goal.done).length;

  int get remainingCount => _goals.where((goal) => !goal.done).length;

  void _openAddGoalSheet() {
    final titleCtrl = TextEditingController();
    final courseCtrl = TextEditingController();
    final hoursCtrl = TextEditingController(text: '2');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 18, 16, bottomInset + 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Study Goal',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Goal title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: courseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Course',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hoursCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hours',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;

                  final course = courseCtrl.text.trim().isEmpty
                      ? 'General'
                      : courseCtrl.text.trim();
                  final parsedHours = int.tryParse(hoursCtrl.text.trim()) ?? 1;
                  final hours = parsedHours < 1 ? 1 : parsedHours;

                  setState(() {
                    _goals.insert(
                      0,
                      StudyGoal(title: title, course: course, hours: hours),
                    );
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner - Phase 3')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total hours',
                    value: '$totalHours',
                    icon: Icons.schedule,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'Completed goals',
                    value: '$completedCount',
                    icon: Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'Remaining goals',
                    value: '$remainingCount',
                    icon: Icons.pending_actions,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _goals.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No study goals yet. Tap + to add your first goal.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _goals.length,
                    itemBuilder: (context, index) {
                      final goal = _goals[index];
                      return Dismissible(
                        key: ObjectKey(goal),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          setState(() => _goals.removeAt(index));
                        },
                        background: Container(
                          color: Colors.red.shade400,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          child: CheckboxListTile(
                            value: goal.done,
                            onChanged: (val) {
                              setState(() => goal.done = val ?? false);
                            },
                            title: Text(
                              goal.title,
                              style: TextStyle(
                                decoration: goal.done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text('${goal.course} • ${goal.hours} hours'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}
