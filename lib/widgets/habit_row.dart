import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

/// A single journal habit row with generous touch targets (60px+ row height, 48x48 delete target),
/// tactile circular check state, and honest computed streak count.
class HabitRow extends StatelessWidget {
  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const HabitRow({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.journal;
    final isDone = habit.isDoneOn(today);
    final streak = habit.streakAsOf(today);

    return Semantics(
      label: '${habit.title}, ${isDone ? 'selesai' : 'belum selesai'}',
      checked: isDone,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Tactile circular ink check mark (deliberate circle only for check state)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? palette.accent : Colors.transparent,
                      border: Border.all(
                        color: isDone ? palette.accent : palette.inkSecondary,
                        width: 1.75,
                      ),
                    ),
                    child: isDone
                        ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: palette.onAccent,
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  // Habit title and optional real streak
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          habit.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                            color: isDone
                                ? palette.inkSecondary
                                : palette.inkPrimary,
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: palette.inkSecondary,
                          ),
                        ),
                        if (streak > 0) ...[
                          const SizedBox(height: 3),
                          Text(
                            '$streak hari beruntun',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDone
                                  ? palette.accent
                                  : palette.inkSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Minimum 48x48 touch target for delete button
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Hapus kebiasaan',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: palette.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
