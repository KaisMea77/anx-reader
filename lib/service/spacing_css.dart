// FILE PATH: lib/service/spacing_css.dart  (NEW file - logic only)
//
// "Natural spacing" for the reading page.
//
// Justified text stretches the gaps between words whenever a line is short
// ("feather,    they    would    be"). This file builds a small block of CSS
// that can
//   * align paragraphs to the start of the line (no stretching), and/or
//   * make the gaps between words wider or narrower.
// The block is written INSIDE the app's own "custom CSS" setting between two
// marker comments, so anything you wrote there yourself is never touched, and
// the block can be replaced or removed cleanly.
//
// Pure Dart (no Flutter or project imports) so it can be tested on its own.

const String spacingStartMarker = '/* anx-natural-spacing:start */';
const String spacingEndMarker = '/* anx-natural-spacing:end */';

/// Smallest and largest word spacing offered, in em.
const double minWordSpacing = -0.15;
const double maxWordSpacing = 0.4;

double clampWordSpacing(double value) {
  if (value.isNaN) return 0;
  if (value < minWordSpacing) return minWordSpacing;
  if (value > maxWordSpacing) return maxWordSpacing;
  // One step is 0.01 em: avoid values like 0.10000000000000002.
  return (value * 100).roundToDouble() / 100;
}

/// The CSS block, or an empty string when nothing needs to change.
String buildSpacingBlock({
  required bool natural,
  required double wordSpacingEm,
}) {
  final ws = clampWordSpacing(wordSpacingEm);
  if (!natural && ws == 0) return '';
  final b = StringBuffer()..writeln(spacingStartMarker);
  if (ws != 0) {
    b.writeln('html, body, body * { word-spacing: ${_em(ws)} !important; }');
  }
  if (natural) {
    // Same elements the app aligns itself, but beating its rule; centred
    // paragraphs stay centred.
    b.writeln(
      'p, li, blockquote, dd, '
      'div:not(:has(*:not(b, a, em, i, strong, u, span))), font '
      '{ text-align: start !important; text-justify: auto !important; }',
    );
    b.writeln(
      '.anx-text-center, [align="center"], '
      '[style*="text-align: center"], [style*="text-align:center"] '
      '{ text-align: center !important; }',
    );
  }
  b.write(spacingEndMarker);
  return b.toString();
}

String _em(double v) {
  final s = v.toStringAsFixed(2);
  // 0.10 -> 0.1em, -0.05 -> -0.05em
  final trimmed = s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '') : s;
  return '${trimmed.endsWith('.') ? trimmed.substring(0, trimmed.length - 1) : trimmed}em';
}

bool hasSpacingBlock(String css) =>
    css.contains(spacingStartMarker) && css.contains(spacingEndMarker);

/// [css] without our block (and with the surrounding blank lines tidied).
String removeSpacingBlock(String css) {
  final start = css.indexOf(spacingStartMarker);
  if (start < 0) return css;
  final endMarker = css.indexOf(spacingEndMarker, start);
  if (endMarker < 0) {
    // A half-written block: drop everything from its start marker.
    return css.substring(0, start).trimRight();
  }
  final end = endMarker + spacingEndMarker.length;
  final before = css.substring(0, start).trimRight();
  final after = css.substring(end).trimLeft();
  if (before.isEmpty) return after;
  if (after.isEmpty) return before;
  return '$before\n\n$after';
}

/// Puts [block] into [css] in place of any earlier block. An empty [block]
/// just removes the old one. The user's own CSS is kept as it was.
String mergeSpacingBlock(String css, String block) {
  final clean = removeSpacingBlock(css);
  if (block.isEmpty) return clean;
  if (clean.trim().isEmpty) return block;
  return '$clean\n\n$block';
}
