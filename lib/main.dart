
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'قائمة المهام',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const TodoHomePage(),
    );
  }
}

class Task {
  String id;
  String title;
  bool done;

  Task({required this.id, required this.title, this.done = false});

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
      };
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({Key? key}) : super(key: key);

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final TextEditingController _controller = TextEditingController();
  final String _storageKey = 'todo_tasks_v1';
  List<Task> _tasks = [];
  late SharedPreferences _prefs;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    _prefs = await SharedPreferences.getInstance();
    final String? raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
        _tasks = decoded
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        // If parsing fails, start with empty list
        _tasks = [];
      }
    }
    setState(() {});
  }

  Future<void> _saveTasks() async {
    final String raw = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await _prefs.setString(_storageKey, raw);
  }

  void _addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final task = Task(id: DateTime.now().millisecondsSinceEpoch.toString(), title: trimmed);
    setState(() {
      _tasks.insert(0, task);
      _controller.clear();
    });
    _saveTasks();
  }

  void _toggleDone(int index) {
    setState(() {
      _tasks[index].done = !_tasks[index].done;
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    final removed = _tasks.removeAt(index);
    setState(() {});
    _saveTasks();

    // SnackBar with undo
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حذف: "${removed.title}"'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            setState(() {
              _tasks.insert(index, removed);
            });
            _saveTasks();
          },
        ),
      ),
    );
  }

  void _editTask(int index) async {
    final controller = TextEditingController(text: _tasks[index].title);
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل المهمة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (v) => Navigator.of(context).pop(v),
          decoration: const InputDecoration(hintText: 'اكتب المهمة هنا'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result != null) {
      final trimmed = result.trim();
      if (trimmed.isEmpty) return;
      setState(() {
        _tasks[index].title = trimmed;
      });
      _saveTasks();
    }
  }

  void _clearCompleted() {
    setState(() {
      _tasks.removeWhere((t) => t.done);
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('قائمة المهام'),
          actions: [
            IconButton(
              tooltip: 'حذف المكتمل',
              onPressed: _tasks.any((t) => t.done) ? _clearCompleted : null,
              icon: const Icon(Icons.delete_sweep),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _addTask,
                        decoration: InputDecoration(
                          hintText: 'أضف مهمة جديدة',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            tooltip: 'إضافة',
                            onPressed: () => _addTask(_controller.text),
                            icon: const Icon(Icons.add),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.inbox, size: 64),
                            SizedBox(height: 12),
                            Text('لا توجد مهام — أضف مهمة جديدة'),
                          ],
                        ),
                      )
                    : ReorderableListView.builder(
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            final item = _tasks.removeAt(oldIndex);
                            _tasks.insert(newIndex, item);
                          });
                          _saveTasks();
                        },
                        itemCount: _tasks.length,
                        buildDefaultDragHandles: true,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Dismissible(
                            key: ValueKey(task.id),
                            direction: DismissDirection.startToEnd,
                            onDismissed: (_) => _deleteTask(index),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.redAccent,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            child: ListTile(
                              leading: ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle),
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.done ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              onTap: () => _toggleDone(index),
                              onLongPress: () => _editTask(index),
                              trailing: Checkbox(
                                value: task.done,
                                onChanged: (_) => _toggleDone(index),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
