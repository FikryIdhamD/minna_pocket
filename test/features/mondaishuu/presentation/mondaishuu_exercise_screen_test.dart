import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:minna_pocket/features/mondaishuu/presentation/screens/mondaishuu_exercise_screen.dart';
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
  _MemoryUserDataFile() : super('test_ms_user_data.json');
  @override
  Future<UserData> load() async => const UserData();
  @override
  Future<void> save(UserData data) async {}
}

void main() {
  testWidgets(
      'MondaishuuExerciseScreen menyembunyikan Lihat jawaban sebelum Periksa dan menampilkannya setelah salah',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final setJson =
        jsonDecode(File('assets/book1/mondaishuu/MS01.json').readAsStringSync())
            as JsonMap;
    final msSet = MondaishuuSet.fromJson(setJson);
    // Latihan 2 tidak memakai gambar header sehingga ringan di widget test.
    final ex2 = msSet.exercises.firstWhere((e) => e.no == 2);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) =>
              MondaishuuExerciseScreen(setId: msSet.id, exNo: ex2.no),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          userDataFileProvider.overrideWithValue(_MemoryUserDataFile()),
          mondaishuuProvider(msSet.id).overrideWith((_) async => msSet),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Sebelum Periksa: tidak ada tombol/tooltip "Lihat jawaban".
    expect(find.byTooltip(S.showAnswer), findsNothing);
    expect(find.textContaining(S.showAnswer), findsNothing);

    // Isi jawaban yang salah di soal pertama, lalu tekan Periksa.
    await tester.enterText(find.byType(KanaTextField).first, 'zzzzz');
    await tester.pump();
    await tester.tap(find.text(S.check));
    await tester.pumpAndSettle();

    // Setelah Periksa & ada yang salah: tombol "💡 Lihat jawaban" muncul.
    final showBtns = find.text('💡 ${S.showAnswer}');
    expect(showBtns, findsWidgets);

    await tester.ensureVisible(showBtns.first);
    await tester.pumpAndSettle();
    await tester.tap(showBtns.first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Jawaban: '), findsOneWidget);
  });
}
