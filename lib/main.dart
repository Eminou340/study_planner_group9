import 'package:flutter/material.dart';

void main() {
  runApp(const MyStudyPlannerApp());
}

// STATIC: Main root widget that sets up the app theme and starting screen
class MyStudyPlannerApp extends StatelessWidget {
  const MyStudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

// STATIC: Home screen layout with fixed study goals
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: Top app bar showing the project title
      appBar: AppBar(
        title: const Text('My Study Planner'),
      ),
      // STATIC: Main body area with padding around the content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Section heading above the goals list
            const Text(
              'My Study Goals',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // STATIC: Hard-coded list of sample study goals
            const Card(
              child: ListTile(
                title: Text('Mobile App Development'),
                subtitle: Text('4 hours'),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('Database Systems'),
                subtitle: Text('3 hours'),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('Software Engineering'),
                subtitle: Text('2 hours'),
              ),
            ),
          ],
        ),
      ),
      // STATIC: Add button at the bottom right (no action yet)
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}