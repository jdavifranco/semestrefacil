import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pdfrx/pdfrx.dart';

/// The text of one page, line by line, from top to bottom.
typedef PdfPageLines = ({int pageNumber, int pageCount, List<String> lines});

/// Reads the text of a PDF on this device. Nothing leaves the phone.
@injectable
class PdfTextDataSource {
  /// Emits each page as soon as it is read. Throws when the file is not a PDF
  /// or is protected by a password.
  Stream<PdfPageLines> readPages(String path) async* {
    final document = await PdfDocument.openFile(path);
    try {
      final pages = document.pages;
      for (final page in pages) {
        final text = await page.loadText();
        yield (
          pageNumber: page.pageNumber,
          pageCount: pages.length,
          lines: text == null ? const [] : layoutLines(text),
        );
      }
    } finally {
      await document.dispose();
    }
  }
}

/// What separates two pieces of text that sit far apart on the same line, such
/// as the cells of a table row.
const cellSeparator = '   ';

/// Rebuilds the lines of a page from where each word is drawn, the way they
/// look on paper: the cells of a table row end up on one line, separated by
/// [cellSeparator]. The order the PDF stores its text in is no help here, since
/// it often keeps each table column apart.
@visibleForTesting
List<String> layoutLines(PdfPageRawText text) {
  final codes = text.fullText.runes.toList();
  if (codes.length != text.charRects.length) {
    // No position for each character: fall back to the order of the file.
    return [
      for (final line in LineSplitter.split(text.fullText))
        if (line.trim().isNotEmpty) line.trim(),
    ];
  }

  // Words come from the PDF's own spaces and line breaks, which know the width
  // of each letter. Measuring gaps between letters would split words at narrow
  // ones, like "1".
  final words = <_Word>[];
  _Word? word;
  for (final (index, code) in codes.indexed) {
    final rect = text.charRects[index];
    if (code <= 0x20 || code == 0xA0 || rect.isEmpty) {
      word = null;
      continue;
    }
    final char = String.fromCharCode(code);
    if (word != null && word.continuesWith(rect)) {
      word.add(char, rect);
    } else {
      word = _Word(char, rect);
      words.add(word);
    }
  }
  words.sort((a, b) => b.center.compareTo(a.center));

  // A word belongs to the line above when its middle falls within that line's
  // height. Comparing middles, not baselines, keeps descenders on their line.
  final rows = <_Row>[];
  for (final word in words) {
    final row = rows.lastOrNull;
    if (row != null && word.center > row.bottom && word.center < row.top) {
      row.add(word);
    } else {
      rows.add(_Row(word));
    }
  }

  return [
    for (final row in rows)
      if (row.toText() case final line when line.isNotEmpty) line,
  ];
}

class _Word {
  final buffer = StringBuffer();
  double left;
  double right;
  double top;
  double bottom;

  _Word(String char, PdfRect rect)
    : left = rect.left,
      right = rect.right,
      top = rect.top,
      bottom = rect.bottom {
    buffer.write(char);
  }

  double get center => (top + bottom) / 2;

  /// Whether a letter drawn at [rect] comes right after this word, on the same
  /// line.
  bool continuesWith(PdfRect rect) {
    final middle = (rect.top + rect.bottom) / 2;
    return middle > bottom && middle < top && rect.left >= left;
  }

  void add(String char, PdfRect rect) {
    buffer.write(char);
    if (rect.left < left) left = rect.left;
    if (rect.right > right) right = rect.right;
    if (rect.top > top) top = rect.top;
    if (rect.bottom < bottom) bottom = rect.bottom;
  }
}

class _Row {
  final words = <_Word>[];
  double top;
  double bottom;

  _Row(_Word first) : top = first.top, bottom = first.bottom {
    words.add(first);
  }

  void add(_Word word) {
    words.add(word);
    if (word.top > top) top = word.top;
    if (word.bottom < bottom) bottom = word.bottom;
  }

  String toText() {
    words.sort((a, b) => a.left.compareTo(b.left));
    // The row's height stands in for the font size. Words of a sentence are a
    // space apart, about a quarter of it; table columns are much further.
    final height = top - bottom;
    final buffer = StringBuffer();
    _Word? previous;
    for (final word in words) {
      if (previous != null) {
        final gap = word.left - previous.right;
        buffer.write(gap > height * 1.2 ? cellSeparator : ' ');
      }
      buffer.write(word.buffer);
      previous = word;
    }
    return buffer.toString().trim();
  }
}
