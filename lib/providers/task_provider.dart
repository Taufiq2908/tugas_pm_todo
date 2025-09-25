import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  final List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  void addTask(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void toggleTaskStatus(int index) {
    _tasks[index].toggleDone();
    notifyListeners();
  }

  void removeTask(int index) {
    _tasks.removeAt(index);
    notifyListeners();
  }

  // Hitung jumlah task aktif
  int get activeTaskCount =>
      _tasks.where((task) => !task.isDone).length;

  // Filter task
  List<Task> filteredTasks(String filter) {
    if (filter == "Active") {
      return _tasks.where((task) => !task.isDone).toList();
    } else if (filter == "Done") {
      return _tasks.where((task) => task.isDone).toList();
    }
    return _tasks; // All
  }
}
