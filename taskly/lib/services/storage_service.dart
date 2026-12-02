import 'package:hive_flutter/hive_flutter.dart';

import '../models/task_model.dart';

/// Semua operasi database (CRUD) dikumpulkan di sini
class StorageService {
  static const String boxName = 'tasks_box';
  static late Box<TaskModel> _box;

  /// Dipanggil sekali di main()
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskModelAdapter());
    _box = await Hive.openBox<TaskModel>(boxName);
  }

  /// Box dipakai UI (ValueListenableBuilder) agar tampilan otomatis update
  static Box<TaskModel> get box => _box;

  static TaskModel? getTask(String id) => _box.get(id);

  /// CREATE
  static Future<void> addTask(TaskModel task) => _box.put(task.id, task);

  /// UPDATE (key sama = data lama ditimpa)
  static Future<void> updateTask(TaskModel task) => _box.put(task.id, task);

  /// DELETE
  static Future<void> deleteTask(String id) => _box.delete(id);

  /// Ubah status selesai <-> belum selesai
  static Future<void> toggleStatus(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.isDone = !task.isDone;
    await _box.put(id, task);
  }
}
