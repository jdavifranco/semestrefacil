import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:semestrefacil/data/syllabus/datasource/pdf_text_datasource.dart';

/// Builds a page from words drawn at ([left], [baseline]), in the order the
/// file stores them. Letters are 6 points wide and 10 tall.
PdfPageRawText page(List<(String, double left, double baseline)> words) {
  final text = StringBuffer();
  final rects = <PdfRect>[];
  for (final (word, left, baseline) in words) {
    for (final (index, char) in word.split('').indexed) {
      final x = left + index * 6;
      text.write(char);
      rects.add(PdfRect(x, baseline + 10, x + 5.5, baseline));
    }
    // The space the PDF reader adds between words has no size.
    text.write(' ');
    rects.add(PdfRect(left, baseline, left, baseline));
  }
  return PdfPageRawText(text.toString(), rects);
}

void main() {
  test('rebuilds the rows of a table stored column by column', () {
    final lines = layoutLines(
      page([
        ('Data', 100, 700),
        ('28/09', 100, 680),
        ('02/10', 100, 660),
        ('Descrição', 200, 700),
        ('Prova', 200, 680),
        ('1', 236, 680),
        ('Lista', 200, 660),
        ('2', 236, 660),
      ]),
    );

    expect(lines, [
      'Data${cellSeparator}Descrição',
      '28/09${cellSeparator}Prova 1',
      '02/10${cellSeparator}Lista 2',
    ]);
  });

  test('keeps a word whole however narrow its letters', () {
    final rects = [
      for (var index = 0; index < 4; index++)
        // "1" is drawn much narrower than the room it takes.
        PdfRect(100.0 + index * 6, 710, 100.0 + index * 6 + 2, 700),
    ];

    expect(layoutLines(PdfPageRawText('1111', rects)), ['1111']);
  });

  test('keeps letters that drop below the line on it', () {
    final lines = layoutLines(
      PdfPageRawText('ag', const [
        PdfRect(100, 707, 105, 700),
        PdfRect(106, 707, 111, 697),
      ]),
    );

    expect(lines, ['ag']);
  });

  test('falls back to the stored order without positions', () {
    final lines = layoutLines(PdfPageRawText('Prova 1\r\nLista 2', const []));

    expect(lines, ['Prova 1', 'Lista 2']);
  });
}
