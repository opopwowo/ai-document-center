import 'dart:math';

/// 產生唯一識別碼（時間戳 + 亂數，base36 精簡）。
///
/// 供文件 id 使用；同一毫秒內多次呼叫亦不易碰撞。
String generateId() {
  final String ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final String rand = Random().nextInt(0x7fffffff).toRadixString(36);
  return '$ts-$rand';
}
