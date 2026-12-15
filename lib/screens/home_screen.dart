import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/daily_summary.dart';
import '../widgets/habit_row.dart';

class HomeScreen extends StatefulWidget {
  final HabitStorage storage;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.storage,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> _habits = [];
  bool _isLoading = true;
  String? _errorMessage;

  DateTime get _today => DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final loaded = await widget.storage.loadHabits();
      if (!mounted) return;
      setState(() {
        _habits = loaded;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Data tidak dapat dibaca dari penyimpanan lokal ($e).';
        _isLoading = false;
      });
    }
  }

  Future<void> _persistHabits() async {
    try {
      await widget.storage.saveHabits(_habits);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan perubahan ke memori perangkat.'),
        ),
      );
    }
  }

  Future<void> _openAddHabitSheet() async {
    final title = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.journal.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => const AddHabitSheet(),
    );

    if (title == null || title.isEmpty) return;

    final newHabit = Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
    );

    setState(() {
      _habits = [..._habits, newHabit];
    });
    await _persistHabits();
  }

  Future<void> _toggleHabit(int index) async {
    final updated = List<Habit>.from(_habits);
    updated[index] = updated[index].toggleOn(_today);

    setState(() {
      _habits = updated;
    });
    await _persistHabits();
  }

  Future<void> _deleteHabit(int index) async {
    final removed = _habits[index];
    final updated = List<Habit>.from(_habits)..removeAt(index);

    setState(() {
      _habits = updated;
    });
    await _persistHabits();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('"${removed.title}" dihapus.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () async {
              final restored = List<Habit>.from(_habits);
              final targetIndex = index.clamp(0, restored.length);
              restored.insert(targetIndex, removed);
              setState(() {
                _habits = restored;
              });
              await _persistHabits();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.journal;
    final completedToday = _habits.where((h) => h.isDoneOn(_today)).length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(
          'Jurnal Harian',
          style: TextStyle(
            fontFamily: AppTheme.editorialSerif,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: palette.inkPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: widget.onToggleTheme,
              tooltip: widget.isDarkMode
                  ? 'Ganti ke mode terang'
                  : 'Ganti ke mode gelap',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(
                widget.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: palette.inkPrimary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _buildBody(palette, completedToday),
          ),
        ),
      ),
      floatingActionButton: _isLoading || _errorMessage != null
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddHabitSheet,
              backgroundColor: palette.accent,
              foregroundColor: palette.onAccent,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Tambah Habit',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
    );
  }

  Widget _buildBody(JournalPalette palette, int completedToday) {
    // 1. Loading State (R-27)
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: palette.accent,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Memuat jurnal kebiasaan...',
              style: TextStyle(fontSize: 14, color: palette.inkSecondary),
            ),
          ],
        ),
      );
    }

    // 2. Error State (R-27)
    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 32, color: palette.error),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat jurnal',
                style: TextStyle(
                  fontFamily: AppTheme.editorialSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: palette.inkSecondary),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _loadHabits,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Muat Ulang'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Content & Empty States (R-27)
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
      children: [
        DailySummary(
          today: _today,
          completed: completedToday,
          total: _habits.length,
        ),
        const SizedBox(height: 28),
        Divider(height: 1, color: palette.hairline),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daftar Kebiasaan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: palette.inkPrimary,
              ),
            ),
            if (_habits.isNotEmpty)
              Text(
                '${_habits.length} item',
                style: TextStyle(
                  fontSize: 13,
                  color: palette.inkSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_habits.isEmpty)
          _buildEmptyState(palette)
        else
          Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.hairline),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Column(
                children: [
                  for (var i = 0; i < _habits.length; i++) ...[
                    HabitRow(
                      habit: _habits[i],
                      today: _today,
                      onToggle: () => _toggleHabit(i),
                      onDelete: () => _deleteHabit(i),
                    ),
                    if (i < _habits.length - 1)
                      Divider(
                        height: 1,
                        indent: 14,
                        endIndent: 14,
                        color: palette.hairline,
                      ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(JournalPalette palette) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halaman ini masih kosong',
            style: TextStyle(
              fontFamily: AppTheme.editorialSerif,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: palette.inkPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada kebiasaan yang disimpan di perangkat ini. Mulai dari satu rutinitas ringan yang ingin kamu jaga setiap hari.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: palette.inkSecondary,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _openAddHabitSheet,
              style: FilledButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: palette.onAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Tambah Kebiasaan Pertama',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
