import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minna_pocket/features/renshuu/presentation/screens/renshuu_b_screen.dart';
import 'package:minna_pocket/services/content_service/domain/providers/content_providers.dart';
import 'package:minna_pocket/services/progress_service/data/datasource/user_data_file.dart';
import 'package:minna_pocket/services/progress_service/domain/providers/user_data_provider.dart';
import 'package:minna_pocket/shared/domain/models/models.dart';
import 'package:minna_pocket/shared/domain/providers/settings_provider.dart';
import 'package:minna_pocket/shared/theme/app_theme.dart';
import 'package:minna_pocket/shared/utils/strings.dart';
import 'package:minna_pocket/shared/widgets/kana_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryUserDataFile extends UserDataFile {
  _MemoryUserDataFile() : super('test_user_data.json');
  @override
  Future<UserData> load() async => const UserData();
  @override
  Future<void> save(UserData data) async {}
}

void main() {
  testWidgets(
      'RenshuuBScreen menyediakan kotak isian, menyimpan jawaban, dan menghapus lewat clearAnswers',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final lessonJson =
        jsonDecode(File('assets/book1/lessons/L01.json').readAsStringSync())
            as JsonMap;
    final manifestJson =
        jsonDecode(File('assets/book1/manifest.json').readAsStringSync())
            as JsonMap;
    final lesson = Lesson.fromJson(lessonJson);
    final manifest = BookManifest.fromJson(manifestJson);

    // Pakai nomor 3 (tanpa gambar figure) agar tes tidak bergantung pada decoding asset gambar.
    final item3 = lesson.sections.renshuuB!.items.firstWhere((x) => x.no == 3);
    final firstKey = '${item3.questions.first.id}#0';

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          userDataFileProvider.overrideWithValue(_MemoryUserDataFile()),
          initialUserDataProvider.overrideWithValue(
            UserData(answers: {firstKey: 'やまださんは'}),
          ),
          lessonProvider(1).overrideWith((_) async => lesson),
          manifestProvider.overrideWith((_) async => manifest),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return MaterialApp(
              theme: AppTheme.light(),
              home: const RenshuuBScreen(lesson: 1, no: 3),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(KanaTextField);
    expect(fields, findsNWidgets(item3.questions.length));
    expect(find.text('やまださんは'), findsOneWidget);

    // Ketik jawaban romaji di soal ke-2 dan pastikan terkonversi serta tersimpan.
    final secondKey = '${item3.questions[1].id}#0';
    await tester.enterText(fields.at(1), 'watashi');
    await tester.pump();
    expect(container.read(userDataProvider).answers[secondKey], 'わたし');

    // Tekan "Hapus jawaban & ulangi" dan pastikan semua jawaban nomor 3 terhapus.
    await tester.scrollUntilVisible(
      find.text(S.clearAnswers),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(S.clearAnswers));
    await tester.pumpAndSettle();

    expect(container.read(userDataProvider).answers[firstKey], isNull);
    expect(container.read(userDataProvider).answers[secondKey], isNull);
    expect(find.text('やまださんは'), findsNothing);
    expect(find.text('わたし'), findsNothing);
  });
}
