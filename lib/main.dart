import 'package:flutter/material.dart';
import 'database_helper.dart';

// Group 9 - Phase 5
// 26502/2024, 26398/2024, 27133/2024

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initDatabase();
  runApp(const StudyPlannerApp());
}

// STATIC: Root application theme and entry screen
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

// STATIC: Reusable summary card for Phase 3 statistics row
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

// LOGIC: Main screen state, getters, DB persistence, and navigation
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final List<Map<String, dynamic>> _goals = [];
  bool _isLoading = true;

  int get totalHours =>
      _goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));

  int get completedCount =>
      _goals.where((goal) => goal['done'] == true).length;

  int get remainingCount =>
      _goals.where((goal) => goal['done'] != true).length;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final savedGoals = await DatabaseHelper.instance.getGoals();
    if (!mounted) return;
    setState(() {
      _goals
        ..clear()
        ..addAll(savedGoals);
      _isLoading = false;
    });
  }

  // CONNECTION: Opens AddGoalScreen, persists to SQLite, updates state
  Future<void> _openAddGoalScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddGoalScreen()),
    );

    if (result == null || !mounted) return;

    final id = await DatabaseHelper.instance.insertGoal(result);
    if (!mounted) return;

    setState(() {
      _goals.insert(0, {
        'id': id,
        'subject': result['subject'],
        'hours': result['hours'],
        'done': false,
      });
    });
  }

  Future<void> _toggleGoalDone(int index, bool done) async {
    final goal = _goals[index];
    final id = goal['id'] as int;

    await DatabaseHelper.instance.updateGoal(id, done);
    if (!mounted) return;

    setState(() {
      goal['done'] = done;
    });
  }

  Future<void> _deleteGoal(int index) async {
    final goal = _goals[index];
    final id = goal['id'] as int;

    await DatabaseHelper.instance.deleteGoal(id);
    if (!mounted) return;

    setState(() {
      _goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner - Phase 5')),
      body: Column(
        children: [
          // STATIC: Phase 3 statistics row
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _goals.isEmpty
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
                          final isDone = goal['done'] == true;
                          final goalId = goal['id'];
                          return Dismissible(
                            key: ValueKey('goal_$goalId'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _deleteGoal(index),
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
                                value: isDone,
                                onChanged: (val) =>
                                    _toggleGoalDone(index, val ?? false),
                                title: Text(
                                  goal['subject'] as String,
                                  style: TextStyle(
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text('${goal['hours']} hours'),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      // CONNECTION: Triggers navigation to AddGoalScreen
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// LOGIC & STATIC: Second screen for adding a goal with validation
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hoursText = _hoursController.text.trim();
    final hours = int.tryParse(hoursText);

    if (subject.isEmpty) {
      setState(() => _errorMessage = 'Please enter a subject name.');
      return;
    }
    if (hours == null || hours <= 0) {
      setState(() => _errorMessage = 'Hours must be a number greater than 0.');
      return;
    }

    Navigator.pop<Map<String, dynamic>>(
      context,
      {
        'subject': subject,
        'hours': hours,
        'done': false,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Study Goal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Hours',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _saveGoal,
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }
}