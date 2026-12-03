/// `target` の上限。サーバー（web `packages/shared/src/context.ts` の `MAX_TARGET_*`）の上限:
/// screen 512 / id 128 / path 512 / label 200（UTF-16 長）。
/// サーバーは screen・id・path が上限を超えると target ごと捨て、label だけは切り詰める。
/// SDK は捨てられないよう、送信前にいずれも上限内へ切り詰める（SDK 独自の方針）。
/// rect の絶対値 1,000,000 以下という制約は SDK 独自で、サーバーは有限値であることだけを確認する。
class FeedpulseTargetLimits {
  const FeedpulseTargetLimits({
    this.maxLabel = 80,
    this.maxId = serverMaxId,
    this.maxPath = serverMaxPath,
    this.maxScreen = serverMaxScreen,
  });

  static const int serverMaxScreen = 512;
  static const int serverMaxId = 128;
  static const int serverMaxPath = 512;
  static const int serverMaxLabel = 200;
  static const double serverMaxRectAbs = 1000000;

  /// ラベルは先頭この文字数まで。既定 80、サーバー上限 200 を超えない。
  final int maxLabel;
  final int maxId;
  final int maxPath;
  final int maxScreen;
}

final RegExp _controlChars = RegExp(r'[\u0000-\u001F\u007F-\u009F  ]');
final RegExp _spaces = RegExp(r'\s+');

/// サーバーの ID 正規化に合わせ、内部の空白は変えず UTF-16 長を制限する。
String? sanitizeTargetId(
  String? input, [
  int max = FeedpulseTargetLimits.serverMaxId,
]) {
  if (input == null || max <= 0) return null;
  final cleaned = input.replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '').trim();
  if (cleaned.isEmpty) return null;
  if (cleaned.length <= max) return cleaned;
  final out = StringBuffer();
  var length = 0;
  for (final rune in cleaned.runes) {
    final units = rune > 0xffff ? 2 : 1;
    if (length + units > max) break;
    out.writeCharCode(rune);
    length += units;
  }
  return out.toString().trimRight();
}

/// 制御文字を空白に置き、空白を畳み、UTF-16 長 [max] 以内に切る（rune 単位で切る）。空なら null。
String? sanitizeTargetString(String? input, int max) {
  if (input == null || max <= 0) return null;
  final cleaned = input
      .replaceAll(_controlChars, ' ')
      .replaceAll(_spaces, ' ')
      .trim();
  if (cleaned.isEmpty) return null;
  if (cleaned.length <= max) return cleaned;
  final out = StringBuffer();
  var len = 0;
  for (final r in cleaned.runes) {
    final unit = r > 0xFFFF ? 2 : 1;
    if (len + unit > max) break;
    out.writeCharCode(r);
    len += unit;
  }
  final text = out.toString().trimRight();
  return text.isEmpty ? null : text;
}
