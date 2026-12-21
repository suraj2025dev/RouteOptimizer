/// Splits a dictated transcript into one address per stop. The driver says "next" (or "next stop", "new stop",
/// "then", or Nepali "अर्को") between addresses; pauses that Whisper writes as full stops or new lines also split.
/// Pure logic; tested in test/dictation_test.dart.
class Dictation {
  static final _separators = RegExp(
    r'\s*(?:\bnext\s+(?:stop|address|one)\b|\bnew\s+stop\b|\bnext\b|\band\s+then\b|\bthen\b|अर्को|[;\n]|\.(?=\s|$)(?<!\b(?:st|rd|ave|dr|no|mt|ct|pl)\.))\s*',
    caseSensitive: false,
  );
  static final _leadingFiller = RegExp(r'^(?:(?:um+|uh+|okay|ok|so|first|stop\s+(?:one|two|three|\d+)|address)\b[\s,:-]*)+', caseSensitive: false);

  static List<String> split(String transcript) => transcript
      .split(_separators)
      .map((s) => s.replaceFirst(_leadingFiller, '').replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'^[,\s]+|[,\s]+$'), ''))
      .where((s) => RegExp(r'[A-Za-z0-9\u0900-\u097f]').hasMatch(s) && s.length >= 3)
      .toList();
}
