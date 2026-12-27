import 'package:flutter/material.dart';

const Color teal = Color(0xFF0F5C5C);
const Color paleTeal = Color(0xFFE8F1F0);

void main() => runApp(const TodoApp());

// Model: one task.
class Task {
  Task(this.title);

  final String title;
  bool done = false;
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: teal),
      home: const TaskPage(),
    );
  }
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final List<Task> _tasks = [];
  final TextEditingController _input = TextEditingController();

  int get _remaining => _tasks.where((task) => !task.done).length;

  void _addTask() {
    final title = _input.text.trim();
    if (title.isEmpty) return; // Ignore blank tasks.
    setState(() => _tasks.add(Task(title)));
    _input.clear();
  }

  void _deleteTask(Task task) {
    setState(() => _tasks.remove(task));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paleTeal,
      appBar: AppBar(
        title: Text('My Tasks ($_remaining left)'),
        backgroundColor: teal,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              _buildInput(),
              Expanded(
                child: _tasks.isEmpty ? _buildEmptyState() : _buildList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addTask(),
              decoration: const InputDecoration(
                hintText: 'What needs doing?',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _addTask, child: const Text('Add')),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 64, color: teal),
          SizedBox(height: 12),
          Text('No tasks yet. Add your first one above.'),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: _tasks.length,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Dismissible(
          // The key follows the task even when positions change.
          key: ObjectKey(task),
          onDismissed: (_) => _deleteTask(task),
          background: _deleteBackground(Alignment.centerLeft),
          secondaryBackground: _deleteBackground(Alignment.centerRight),
          child: Card(
            color: Colors.white,
            child: CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              value: task.done,
              onChanged: (value) {
                setState(() => task.done = value ?? false);
              },
              title: Text(
                task.title,
                style: TextStyle(
                  color: task.done ? Colors.grey : Colors.black87,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _deleteBackground(Alignment alignment) {
    return Container(
      color: Colors.red,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}
