/// 共用的輕量格式化工具（不引入 intl，維持小體積、跨平台一致）。
library;

String _two(int n) => n < 10 ? '0$n' : '$n';

/// 格式化為 `yyyy/MM/dd HH:mm`。
String formatDateTime(DateTime dt) {
  final DateTime t = dt.toLocal();
  return '${t.year}/${_two(t.month)}/${_two(t.day)} '
      '${_two(t.hour)}:${_two(t.minute)}';
}

/// 由 OCR 文字推導預設文件名稱：取第一段有意義的文字（M2 起改由 AI 命名）。
///
/// 找不到可用文字時回傳空字串，交由呼叫端套用「掃描文件 + 時間」的預設。
String deriveTitleFromText(String? text, {int maxLen = 18}) {
  if (text == null) return '';
  for (final String rawLine in text.split('\n')) {
    final String line = rawLine.trim();
    // 至少兩個字元、且含中英文或數字，才視為有意義的標題。
    if (line.length >= 2 && RegExp(r'[一-鿿A-Za-z0-9]').hasMatch(line)) {
      return line.length > maxLen ? line.substring(0, maxLen) : line;
    }
  }
  return '';
}
