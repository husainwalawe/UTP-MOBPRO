import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_card.dart';
import 'add_task_page.dart';
import 'detail_task_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Ganti dengan nama kamu
  static const String userName = 'Ucen';

  // State filter & urutan
  String _selectedCategory = 'Semua';
  String _selectedStatus = 'Semua'; // Semua / Belum / Selesai
  bool _ascending = true; // true = deadline terdekat dulu

  /// Sapaan sesuai jam
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  /// Buka halaman tambah tugas; hasilnya berupa pesan untuk SnackBar
  Future<void> _openAddTask() async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskPage()),
    );
    if (message != null && mounted) _showSnack(message);
  }

  /// Buka halaman detail tugas
  Future<void> _openDetail(TaskModel task) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetailTaskPage(taskId: task.id)),
    );
    if (message != null && mounted) _showSnack(message);
  }

  /// Terapkan filter kategori, filter status, lalu urutkan berdasarkan deadline
  List<TaskModel> _applyFilters(List<TaskModel> all) {
    final list = all.where((t) {
      final categoryOk =
          _selectedCategory == 'Semua' || t.category == _selectedCategory;
      final statusOk = _selectedStatus == 'Semua' ||
          (_selectedStatus == 'Belum' && !t.isDone) ||
          (_selectedStatus == 'Selesai' && t.isDone);
      return categoryOk && statusOk;
    }).toList();

    list.sort((a, b) => _ascending
        ? a.deadline.compareTo(b.deadline)
        : b.deadline.compareTo(a.deadline));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Otomatis rebuild setiap data Hive berubah
        child: ValueListenableBuilder<Box<TaskModel>>(
          valueListenable: StorageService.box.listenable(),
          builder: (context, box, _) {
            final all = box.values.toList();
            final doneCount = all.where((t) => t.isDone).length;
            final tasks = _applyFilters(all);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                ProgressCard(total: all.length, done: doneCount),
                const SizedBox(height: 20),
                _buildCategoryFilter(),
                const SizedBox(height: 12),
                _buildStatusFilter(),
                const SizedBox(height: 16),
                _buildListTitle(),
                const SizedBox(height: 8),
                if (tasks.isEmpty)
                  _buildEmptyState(all.isEmpty)
                else
                  ...tasks.map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskCard(
                        task: task,
                        onTap: () => _openDetail(task),
                        onToggle: () => StorageService.toggleStatus(task.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTask,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Tugas'),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.checklist_rounded, color: AppTheme.primaryBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Taskly',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                '${_greeting()}, $userName 👋',
                style: const TextStyle(color: AppTheme.textGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Filter kategori (chip yang bisa digeser)
  Widget _buildCategoryFilter() {
    final options = ['Semua', ...taskCategories];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((cat) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: _selectedCategory == cat,
              onSelected: (_) => setState(() => _selectedCategory = cat),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Filter status: Semua / Belum / Selesai
  Widget _buildStatusFilter() {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: 'Semua', label: Text('Semua')),
          ButtonSegment(value: 'Belum', label: Text('Belum selesai')),
          ButtonSegment(value: 'Selesai', label: Text('Selesai')),
        ],
        selected: {_selectedStatus},
        onSelectionChanged: (s) => setState(() => _selectedStatus = s.first),
      ),
    );
  }

  /// Judul daftar + tombol urutkan deadline
  Widget _buildListTitle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Daftar Tugas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => setState(() => _ascending = !_ascending),
          icon: Icon(
            _ascending
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 18,
          ),
          label: Text(_ascending ? 'Terdekat' : 'Terjauh'),
        ),
      ],
    );
  }

  /// Tampilan saat tidak ada tugas
  Widget _buildEmptyState(bool noTaskAtAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            noTaskAtAll ? Icons.inbox_rounded : Icons.search_off_rounded,
            size: 64,
            color: AppTheme.softGrey,
          ),
          const SizedBox(height: 12),
          Text(
            noTaskAtAll ? 'Belum ada tugas' : 'Tidak ada tugas yang cocok',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            noTaskAtAll
                ? 'Tekan tombol "Tambah Tugas" untuk memulai.'
                : 'Coba ubah filter kategori atau status.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textGrey),
          ),
        ],
      ),
    );
  }
}
