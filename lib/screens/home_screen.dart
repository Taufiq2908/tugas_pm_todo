import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  String _filter = "All"; // Default filter
  Task? _lastRemovedTask;
  int? _lastRemovedIndex;

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.filteredTasks(_filter);

    return Scaffold(
      appBar: AppBar(
        title: const Text("ToDo App - Tugas PM"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _filter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "All", child: Text("All")),
              const PopupMenuItem(value: "Active", child: Text("Active")),
              const PopupMenuItem(value: "Done", child: Text("Done")),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Input tambah task
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: "Tambah Task",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.trim().length >= 3) {
                      taskProvider.addTask(Task(title: _controller.text));
                      _controller.clear();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Judul minimal 3 karakter!"),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: const Text("Tambah"),
                ),
              ],
            ),
          ),
          // Info jumlah aktif
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Tugas aktif: ${taskProvider.activeTaskCount}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          // Daftar Task
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text("Belum ada task"))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final actualIndex =
                          taskProvider.tasks.indexOf(task); // index asli

                      return ListTile(
                        leading: Checkbox(
                          value: task.isDone,
                          onChanged: (val) {
                            taskProvider.toggleTaskStatus(actualIndex);
                          },
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _lastRemovedTask = task;
                            _lastRemovedIndex = actualIndex;
                            taskProvider.removeTask(actualIndex);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text("Task dihapus"),
                                action: SnackBarAction(
                                  label: "Undo",
                                  onPressed: () {
                                    if (_lastRemovedTask != null &&
                                        _lastRemovedIndex != null) {
                                      taskProvider.tasks.insert(
                                          _lastRemovedIndex!, _lastRemovedTask!);
                                      taskProvider.notifyListeners();
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
