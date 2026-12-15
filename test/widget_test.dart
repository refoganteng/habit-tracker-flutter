import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/main.dart';
import 'package:habit_tracker/services/habit_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Full interactive flow: empty, add, validate, toggle, delete + undo, theme toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(HabitTrackerApp(storage: HabitStorage()));
    await tester.pumpAndSettle();

    // 1. Empty state visible
    expect(find.text('Jurnal Harian'), findsOneWidget);
    expect(find.text('Halaman ini masih kosong'), findsOneWidget);
    expect(find.text('Tambah Kebiasaan Pertama'), findsOneWidget);

    // 2. Open add sheet & test empty validation
    await tester.tap(find.text('Tambah Kebiasaan Pertama'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Kebiasaan'));
    await tester.pumpAndSettle();
    expect(find.text('Tulis nama kebiasaan terlebih dahulu.'), findsOneWidget);

    // 3. Submit valid habit
    await tester.enterText(find.byType(TextField), 'Baca buku 10 halaman');
    await tester.tap(find.text('Simpan Kebiasaan'));
    await tester.pumpAndSettle();
    expect(find.text('Baca buku 10 halaman'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text(' / 1'), findsOneWidget);

    // 4. Toggle habit done -> progress updates to 1 / 1 and real streak shows 1 hari beruntun
    await tester.tap(find.text('Baca buku 10 halaman'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('1 hari beruntun'), findsOneWidget);

    // 5. Toggle dark mode
    await tester.tap(find.byTooltip('Ganti ke mode gelap'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Ganti ke mode terang'), findsOneWidget);

    // 6. Delete habit & test undo
    await tester.tap(find.byTooltip('Hapus kebiasaan'));
    await tester.pumpAndSettle();
    expect(find.text('Baca buku 10 halaman'), findsNothing);
    expect(find.text('Urungkan'), findsOneWidget);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.text('Baca buku 10 halaman'), findsOneWidget);
  });
}
