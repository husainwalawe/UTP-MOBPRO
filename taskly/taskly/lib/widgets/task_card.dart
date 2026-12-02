import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';

/// Kartu satu tugas di daftar Home
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final overdue = task.isOverdue;
    final catColor = AppTheme.categoryColor(task.category);
    final dateColor = overdue ? AppTheme.danger : AppTheme.textGrey;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        // Border merah jika terlambat
        side: BorderSide(color: overdue ? AppTheme.danger : AppTheme.softGrey),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Tombol centang selesai
              IconButton(
                onPressed: onToggle,
                icon: Icon(
                  task.isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: task.isDone ? AppTheme.success : AppTheme.textGrey,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: task.isDone ? AppTheme.textGrey : AppTheme.textDark,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Kategori
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(AppTheme.categoryIcon(task.category),
                              size: 15, color: catColor),
                          const SizedBox(width: 4),
                          Text(task.category,
                              style: TextStyle(fontSize: 12, color: catColor)),
                        ]),
                        // Deadline
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.event_rounded, size: 15, color: dateColor),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('d MMM yyyy', 'id_ID')
                                .format(task.deadline),
                            style: TextStyle(fontSize: 12, color: dateColor),
                          ),
                        ]),
                        // Indikator terlambat
                        if (overdue)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.danger.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Terlambat',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.danger,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.textGrey),
            ],
          ),
        ),
      ),
    );
  }
}
