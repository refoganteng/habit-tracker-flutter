/// Data model for a single daily habit.
/// Stores real completion dates (YYYY-MM-DD) so daily status and streak are always genuine.
class Habit {
  final String id;
  final String title;
  final Set<String> completedDates;

  const Habit({
    required this.id,
    required this.title,
    this.completedDates = const {},
  });

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  Habit toggleOn(DateTime date) {
    final key = dateKey(date);
    final updated = Set<String>.from(completedDates);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }
    return Habit(id: id, title: title, completedDates: updated);
  }

  /// Calculates consecutive days completed ending today (or yesterday if today is not yet checked).
  int streakAsOf(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var count = 0;
    while (completedDates.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'completedDates': completedDates.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawDates = json['completedDates'] as List<dynamic>? ?? const [];
    return Habit(
      id: json['id'] as String,
      title: json['title'] as String,
      completedDates: rawDates.map((e) => e.toString()).toSet(),
    );
  }
}
