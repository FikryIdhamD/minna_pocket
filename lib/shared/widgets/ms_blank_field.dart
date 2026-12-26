// @reusable ui: Komponen isian blank Mondaishuu (teks kana, pilihan chip, pilih opsi) untuk Mondaishuu & MixSession.

import 'package:flutter/material.dart';

import '../domain/models/mondaishuu.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/text_theme.dart';
import 'jp_text_view.dart';
import 'kana_text_field.dart';

/// Kotak contoh jawaban yang sudah terisi untuk kartu 例 Mondaishuu.
class MsExampleBlankChip extends StatelessWidget {
  const MsExampleBlankChip({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: p.highlightBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: AppText.jp(1).copyWith(color: p.primaryStrong)),
    );
  }
}

/// Pemilih opsi huruf (a, b, c, ...) lewat bottom sheet untuk blank bertipe `option`.
Future<String?> pickMsOptionSheet(
  BuildContext context,
  List<MsOption> options,
) {
  return showModalBottomSheet<String>(
    context: context,
    builder: (c) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final opt in options)
            ListTile(
              enabled: !opt.usedByExample,
              leading: Text('${opt.key}.', style: AppText.bodyStrong),
              title: JpTextView(opt.jp, size: JpSize.small, interactive: false),
              onTap: opt.usedByExample ? null : () => Navigator.pop(c, opt.key),
            ),
        ],
      ),
    ),
  );
}

/// Builder isian untuk satu blank Mondaishuu (`text`, `sentence`, `free`, `choice`, `option`).
class MsBlankField extends StatelessWidget {
  const MsBlankField({
    super.key,
    required this.blank,
    required this.value,
    required this.state,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  final MsBlank blank;
  final String value;
  final FieldState state;
  final List<MsOption> options;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    switch (blank.type) {
      case BlankType.text:
        return _kanaField(context, p, 110);
      case BlankType.sentence:
      case BlankType.free:
        return _kanaField(context, p, 200);
      case BlankType.choice:
        return Wrap(
          spacing: Sp.x2,
          runSpacing: Sp.x1,
          children: [
            for (final c in blank.choicesJp)
              ChoiceChip(
                label: JpLabel(c),
                selected: value == c.jp,
                onSelected: enabled ? (_) => onChanged(c.jp) : null,
              ),
          ],
        );
      case BlankType.option:
        return ActionChip(
          label: Text(value.isEmpty ? '?' : value),
          backgroundColor: state == FieldState.correct
              ? p.successSubtle
              : (state == FieldState.wrong ? p.dangerSubtle : null),
          onPressed: enabled
              ? () async {
                  final picked = await pickMsOptionSheet(context, options);
                  if (picked != null) onChanged(picked);
                }
              : null,
        );
    }
  }

  Widget _kanaField(BuildContext context, AppPalette p, double width) {
    final focusColor = switch (state) {
      FieldState.correct => p.success,
      FieldState.wrong => p.danger,
      FieldState.normal => p.inkMuted,
    };
    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
              focusedBorder: OutlineInputBorder(
                borderRadius: Radii.smAll,
                borderSide: BorderSide(
                  color: focusColor,
                  width: state == FieldState.normal ? 1.5 : 1.8,
                ),
              ),
            ),
      ),
      child: KanaTextField(
        width: width,
        enabled: enabled,
        initial: value,
        state: state,
        onChanged: onChanged,
      ),
    );
  }
}
