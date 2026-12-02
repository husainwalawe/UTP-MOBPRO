import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'add_task_page.dart';

/// Halaman detail satu tugas (data diambil dari Hive berdasarkan id)
class DetailTaskPage extends StatelessWidget {
  final String taskId;

  const DetailTaskPage({super.key, required this.taskId});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _edit(BuildContext context, TaskModel task) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskPage(task: task)),
    );
    if (message != null && context.mounted) _showSnack(context, message);
  }

  /// Konfirmasi dulu sebelum menghapus
  Future<void> _delete(BuildContext context, TaskModel task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${task.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await StorageService.deleteTask(task.id);
    if (context.mounted) Navigator.pop(context, 'Tugas berhasil dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tugas')),
      body: ValueListenableBuilder<Box<TaskModel>>(
        valueListenable: StorageService.box.listenable(),
        builder: (context, box, _) {
          final task = box.get(taskId);
          // Tugas sudah dihapus: tidak ada yang ditampilkan
          if (task == null) return const SizedBox.shrink();

          final overdue = task.isOverdue;
          final statusText = task.isDone
              ? 'Selesai'
              : (overdue ? 'Belum selesai (Terlambat)' : 'Belum selesai');
          final statusColor = task.isDone
              ? AppTheme.success
              : (overdue ? AppTheme.danger : AppTheme.primaryBlue);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Kartu informasi utama
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.softGrey),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task.description.isEmpty
                          ? 'Tidak ada deskripsi.'
                          : task.description,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: AppTheme.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Kartu info: kategori, deadline, status
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.softGrey),
                ),
                child: Column(
                  children: [
                    _infoRow(
                      AppTheme.categoryIcon(task.category),
                      'Kategori',
                      task.category,
                      AppTheme.categoryColor(task.category),
                    ),
                    _infoRow(
                      Icons.event_rounded,
                      'Deadline',
                      DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                          .format(task.deadline),
                      overdue ? AppTheme.danger : AppTheme.primaryBlue,
                    ),
                    _infoRow(
                      task.isDone
                          ? Icons.check_circle_rounded
                          : Icons.pending_actions_rounded,
                      'Status',
                      statusText,
                      statusColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Tombol tandai selesai / belum selesai
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => StorageService.toggleStatus(task.id),
                  icon: Icon(task.isDone
                      ? Icons.undo_rounded
                      : Icons.check_rounded),
                  label: Text(
                    task.isDone ? 'Tandai Belum Selesai' : 'Tandai Selesai',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _edit(context, task),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: const BorderSide(color: AppTheme.danger),
                        ),
                        onPressed: () => _delete(context, task),
                        icon: const Icon(Icons.delete_rounded),
                        label: const Text('Hapus'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, Color color) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textGrey)),
      subtitle: Text(value,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark)),
    );
  }
}
