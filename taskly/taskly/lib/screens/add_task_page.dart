import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Halaman form tambah tugas.
/// Jika parameter [task] diisi, halaman ini menjadi mode EDIT.
class AddTaskPage extends StatefulWidget {
  final TaskModel? task;

  const AddTaskPage({super.key, this.task});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _category = taskCategories.first;
  DateTime _deadline = DateTime.now();

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    // Mode edit: isi form dengan data lama
    final task = widget.task;
    if (task != null) {
      _titleController.text = task.title;
      _descController.text = task.description;
      _category = task.category;
      _deadline = task.deadline;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  /// Date Picker untuk memilih deadline
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  /// Validasi lalu simpan ke Hive
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final date = DateTime(_deadline.year, _deadline.month, _deadline.day);

    if (_isEdit) {
      final old = widget.task!;
      final updated = TaskModel(
        id: old.id,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        deadline: date,
        isDone: old.isDone,
        createdAt: old.createdAt,
      );
      await StorageService.updateTask(updated);
    } else {
      final newTask = TaskModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        deadline: date,
        createdAt: DateTime.now(),
      );
      await StorageService.addTask(newTask);
    }

    if (!mounted) return;
    // Kirim pesan balik agar halaman sebelumnya menampilkan SnackBar
    Navigator.pop(
      context,
      _isEdit ? 'Tugas berhasil diedit' : 'Tugas berhasil ditambahkan',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label('Judul Tugas'),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration('Contoh: Laporan Praktikum 3'),
              // Validasi: judul tidak boleh kosong
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tugas tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _label('Deskripsi'),
            TextFormField(
              controller: _descController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration('Tulis detail tugas (opsional)'),
            ),
            const SizedBox(height: 20),
            _label('Kategori'),
            Wrap(
              spacing: 8,
              children: taskCategories.map((cat) {
                return ChoiceChip(
                  avatar: Icon(AppTheme.categoryIcon(cat), size: 18),
                  label: Text(cat),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _label('Deadline'),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.softGrey),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_rounded, color: AppTheme.primaryBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                            .format(_deadline),
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                    const Icon(Icons.edit_calendar_rounded,
                        color: AppTheme.textGrey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.softGrey),
    );
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
    );
  }
}
