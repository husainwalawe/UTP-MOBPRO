import 'package:hive/hive.dart';

/// Daftar kategori yang tersedia di aplikasi
const List<String> taskCategories = ['Kuliah', 'Praktikum', 'Pribadi', 'Lainnya'];

/// Model data tugas
class TaskModel {
  String id;
  String title;
  String description;
  String category;
  DateTime deadline;
  bool isDone;
  DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.deadline,
    this.isDone = false,
    required this.createdAt,
  });

  /// Tugas dianggap terlambat jika belum selesai dan deadline sebelum hari ini
  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !isDone && deadline.isBefore(today);
  }
}

/// Adapter manual agar Hive bisa menyimpan TaskModel
/// (ditulis manual supaya tidak perlu build_runner)
class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  // Urutan membaca HARUS sama dengan urutan menulis
  @override
  TaskModel read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final description = reader.readString();
    final category = reader.readString();
    final deadline = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final isDone = reader.readBool();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    return TaskModel(
      id: id,
      title: title,
      description: description,
      category: category,
      deadline: deadline,
      isDone: isDone,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeString(obj.category);
    writer.writeInt(obj.deadline.millisecondsSinceEpoch);
    writer.writeBool(obj.isDone);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
