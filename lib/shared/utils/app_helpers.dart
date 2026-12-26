// @reusable logic: Helper navigasi nomor, konteks buku untuk AI, Mondaishuu per bab, dan format tanggal.

import '../domain/models/lesson.dart';
import '../domain/models/mondaishuu.dart';

/// Mengembalikan set Mondaishuu pertama yang mencakup [lesson], atau null.
MondaishuuMeta? mondaishuuForLesson(List<MondaishuuMeta> list, int lesson) {
  for (final m in list) {
    if (m.lessons.contains(lesson)) return m;
  }
  return null;
}

/// Mengembalikan nomor sebelum dan sesudah [current] di [nums].
({int? prev, int? next}) neighborNumbers(List<int> nums, int current) {
  final idx = nums.indexOf(current);
  return (
    prev: idx > 0 ? nums[idx - 1] : null,
    next: idx >= 0 && idx + 1 < nums.length ? nums[idx + 1] : null,
  );
}

/// Format tanggal YYYYMMDD untuk nama berkas ekspor.
String formatYyyymmdd(DateTime dt) => '${dt.year.toString().padLeft(4, '0')}'
    '${dt.month.toString().padLeft(2, '0')}'
    '${dt.day.toString().padLeft(2, '0')}';

/// Membangun ringkasan isi buku satu bab (maks 1500 karakter) untuk konteks AI.
String lessonBookContext(Lesson l, [String? extra]) {
  final buf = StringBuffer();
  for (final g in l.sections.bunpou) {
    buf.writeln('${g.no}. ${g.titleRich.jp}');
  }
  for (final b in l.sections.bunkei) {
    buf.writeln('${b.jp.jp} — ${b.tr}');
  }
  if (extra != null && extra.isNotEmpty) buf.writeln(extra);
  final s = buf.toString();
  return s.length <= 1500 ? s : s.substring(0, 1500);
}
