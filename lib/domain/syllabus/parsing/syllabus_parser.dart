import 'package:injectable/injectable.dart';

import '../../activities/models/activity.dart';
import '../../common/plain_text.dart';
import '../models/syllabus_draft.dart';

/// Finds the discipline and the dates of its exams, assignments and exercise
/// lists in the text of a syllabus.
///
/// Expects the lines as they look on paper, with the cells of a table row two
/// or more spaces apart. Follows UFOP's syllabus template, with its assessments
/// table and class schedule, but only relies on what most syllabi share: the
/// date of an activity is in the same row as its name.
///
/// Reading the PDF happens elsewhere, so supporting another layout only means
/// changing this class. What it finds is a suggestion that the student checks
/// before saving.
@injectable
class SyllabusParser {
  /// Longer titles are cut at a word, to fit the activity form.
  static const maxTitleLength = 80;

  SyllabusDraft parse({
    required List<String> lines,
    required String fileName,
    required DateTime today,
  }) {
    final rows = [
      for (final line in lines)
        if (line.trim().isNotEmpty) line.trim(),
    ];
    return SyllabusDraft(
      disciplineName: _disciplineName(rows) ?? _nameFromFile(fileName),
      activities: _activities(rows, _baseYear(rows, today)),
    );
  }

  // -------------------------------------------------------------------------
  // Discipline
  // -------------------------------------------------------------------------

  static final _nameLabel = RegExp(
    r'^(?:nome do componente curricular em portugu[eê]s|nome da disciplina|'
    r'componente curricular|disciplina)\s*:\s*',
    caseSensitive: false,
  );

  /// "Plano de Ensino ELT551 - MODELAGEM E ANÁLISE DE SISTEMAS LINEARES".
  static final _codeAndName = RegExp(
    r'plano de ensino\s+[a-z]{2,4}\s?\d{3,4}\s*[-–]\s*(.+)$',
    caseSensitive: false,
  );

  String? _disciplineName(List<String> rows) {
    for (final (index, row) in rows.indexed) {
      final label = _nameLabel.firstMatch(row);
      if (label == null) continue;

      // The label shares its row with the next field's: "...português:   Código:".
      final rest = _cells(row.substring(label.end)).firstOrNull ?? '';
      var name = rest.contains(':') ? '' : rest;
      for (final next in rows.skip(index + 1).take(3)) {
        final cell = _cells(next).first;
        if (cell.contains(':')) break;
        if (name.isEmpty) {
          name = cell;
        } else if (_startsLowerCase(cell)) {
          // Too long for its cell: "Modelagem" / "e Análise de Sistemas Lineares".
          name = '$name $cell';
        } else {
          break;
        }
      }
      final cleaned = _cleanName(name);
      if (cleaned.isNotEmpty) return cleaned;
    }

    for (final row in rows) {
      final match = _codeAndName.firstMatch(row);
      if (match != null) return _cleanName(match[1]!);
    }
    return null;
  }

  String _cleanName(String name) {
    final cleaned = name
        // The semester or class: "Introdução a Libras. (2026/2)".
        .replaceAll(RegExp(r'\([^)]*\d[^)]*\)'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'[\s.;,:\-–]+$'), '')
        .trim();
    return _fixAllCaps(cleaned);
  }

  String _nameFromFile(String fileName) {
    final name = fileName
        .replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return name.isEmpty ? fileName : _capitalize(name);
  }

  static const _lowerCaseWords = {
    'a', 'o', 'as', 'os', 'e', 'de', 'da', 'do', 'das', 'dos', 'em', 'na', //
    'no', 'nas', 'nos', 'para', 'com', 'por', 'à', 'ao', 'aos',
  };
  static final _romanNumeral = RegExp(r'^(?:i{1,3}|iv|v|vi{1,3}|ix|x)$');

  /// "MODELAGEM E ANÁLISE" becomes "Modelagem e Análise".
  String _fixAllCaps(String text) {
    if (text != text.toUpperCase() || text == text.toLowerCase()) return text;
    final words = text.toLowerCase().split(' ');
    return [
      for (final (index, word) in words.indexed)
        if (_romanNumeral.hasMatch(word))
          word.toUpperCase()
        else if (index > 0 && _lowerCaseWords.contains(word))
          word
        else
          _capitalize(word),
    ].join(' ');
  }

  // -------------------------------------------------------------------------
  // Dates
  // -------------------------------------------------------------------------

  /// "21/12", "02/10/26", "12/ 10/2026". Not "2026/2", nor part of a longer
  /// number.
  static final _numericDate = RegExp(
    r'(?<![\d/])(\d{1,2})\s?/\s?(\d{1,2})(?:\s?/\s?(\d{4}|\d{2}))?(?![\d/])',
  );

  static const _months = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', //
    'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
  ];

  /// "15 de setembro", "1º de outubro de 2026".
  static final _writtenDate = RegExp(
    '(?<!\\d)(\\d{1,2})º?\\s+de\\s+(${_months.join('|')}|marco)'
    r'(?:\s+de\s+(\d{4}))?',
    caseSensitive: false,
  );

  /// "2026/2", "2026.1".
  static final _semester = RegExp(r'(?<!\d)(20\d\d)\s?[/.]\s?[12](?!\d)');

  /// Links, signatures and references carry dates that are not activities.
  static final _ignored = RegExp(
    r'https?:|www\.|assinad|acesso em',
    caseSensitive: false,
  );

  /// The year most dates in the syllabus are in, for the ones without a year.
  int _baseYear(List<String> rows, DateTime today) {
    final counts = <int, int>{};
    void count(String? year) {
      final value = _year(year);
      if (value != null) counts[value] = (counts[value] ?? 0) + 1;
    }

    for (final row in rows) {
      if (_ignored.hasMatch(row)) continue;
      for (final match in _numericDate.allMatches(row)) {
        count(match[3]);
      }
      for (final match in _writtenDate.allMatches(row)) {
        count(match[3]);
      }
      for (final match in _semester.allMatches(row)) {
        count(match[1]);
      }
    }
    if (counts.isEmpty) return today.year;
    return counts.entries.reduce((most, entry) {
      final isMore =
          entry.value > most.value ||
          (entry.value == most.value && entry.key > most.key);
      return isMore ? entry : most;
    }).key;
  }

  int? _year(String? text) {
    if (text == null) return null;
    final year = int.parse(text);
    return text.length == 2 ? 2000 + year : year;
  }

  List<_DateMatch> _dates(String row, int baseYear) {
    final found = <_DateMatch>[];
    for (final match in _numericDate.allMatches(row)) {
      final date = _validDate(
        _year(match[3]) ?? baseYear,
        int.parse(match[2]!),
        int.parse(match[1]!),
      );
      if (date != null) {
        found.add((date: date, start: match.start, end: match.end));
      }
    }
    for (final match in _writtenDate.allMatches(row)) {
      final monthName = plainText(match[2]!);
      final month =
          _months.indexWhere((name) => plainText(name) == monthName) + 1;
      final date = _validDate(
        _year(match[3]) ?? baseYear,
        month,
        int.parse(match[1]!),
      );
      if (date != null) {
        found.add((date: date, start: match.start, end: match.end));
      }
    }
    return found..sort((a, b) => a.start.compareTo(b.start));
  }

  DateTime? _validDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1) return null;
    final date = DateTime(year, month, day);
    // Rejects days the month doesn't have, like 31/02.
    return date.month == month && date.day == day ? date : null;
  }

  /// The row's date: the first one, or the end of a period such as
  /// "10/09 a 17/09", which is when the work is due.
  DateTime _dateOf(String row, List<_DateMatch> dates) {
    if (dates.length > 1) {
      final between = row.substring(dates[0].end, dates[1].start);
      if (RegExp(r'^\s*(?:a|até|ate|-|–|—)\s*$').hasMatch(between)) {
        return dates[1].date;
      }
    }
    return dates.first.date;
  }

  // -------------------------------------------------------------------------
  // Activities
  // -------------------------------------------------------------------------

  static final _assessmentsHeader = RegExp(
    r'^(?:atividades avaliativas|avaliacoes|avaliacao\s*:|sistema de avaliacao|'
    r'criterios de avaliacao|distribuicao de pontos|descricao da avaliacao)',
  );
  static final _scheduleHeader = RegExp(
    r'^(?:cronograma|planejamento das aulas|plano de aulas|'
    r'programacao das aulas|calendario)',
  );
  static final _otherHeader = RegExp(
    r'^(?:bibliografia|horario|observac|ementa|objetivo|metodologia|'
    r'conteudo programatico|recursos|referencias|informacoes|contato|'
    r'atendimento)',
  );

  static final _examWords = RegExp(
    r'\b(?:provas?|exames?|testes?|p[1-9]|ex\. especial|'
    r'avaliacao (?:escrita|final|parcial))\b',
  );
  static final _listWords = RegExp(
    r'\b(?:listas?|questionarios?|roteiros?|exercicios?|atividades? praticas?)\b',
  );
  static final _seminarWords = RegExp(r'\bseminarios?\b');

  /// Only at the start: "Relatório final e apresentação" is a report to hand
  /// in, "Apresentação de trabalhos" is not.
  static final _presentationWords = RegExp(r'^apresentac(?:ao|oes)\b');

  /// Enough for a row of the class schedule to be an activity. Narrower than
  /// the words above: "exercícios" or "atividade prática" in the schedule are
  /// usually just a class.
  static final _activityWords = RegExp(
    r'\b(?:provas?|exames?|testes?|p[1-9]|listas?|questionarios?|roteiros?|'
    r'trabalhos?|seminarios?|entregas?|relatorios?)\b',
  );

  /// About an activity, but not one: "Correção da Prova 1".
  static final _notActivity = RegExp(
    r'\b(?:correcao|revisao|vista|devolucao|resultados?|divulgacao|feriado|'
    r'recesso|nao havera|apresentacao (?:da disciplina|do plano|do curso))\b',
  );

  /// Cells that never name an activity: weights, the theory or practice mark,
  /// "N/A".
  static final _noiseCell = RegExp(
    r'^(?:\d+(?:[.,]\d+)?\s*%?(?:\s*ou\s*\d+\s*%?)?|[tp]|t/p|teorica|pratica|'
    r'teorica\s*/\s*pratica|n/a|varias|-|–|—|avaliacao)$',
  );

  /// Left at the start of a cell when the PDF puts columns close together:
  /// "6 Prova 1", "Avaliação T Prova 1".
  static final _leadingNoise = RegExp(
    r'^(?:\d{1,3}|[tp]|t/p|[-–—]|avalia[çc][ãa]o(?=\s+(?:t|p|t/p)\s))\s+',
    caseSensitive: false,
  );

  List<SuggestedActivity> _activities(List<String> rows, int baseYear) {
    final found = <_Found>[];
    var section = _Section.other;

    for (final (index, row) in rows.indexed) {
      if (_ignored.hasMatch(row)) continue;
      final dates = _dates(row, baseYear);
      if (dates.isEmpty) {
        section = _sectionOf(row) ?? section;
        continue;
      }

      final cells = _cellsWithoutDates(row, dates);
      final title = section == _Section.assessments
          ? _assessmentTitle(cells, rows, index)
          : _scheduleTitle(cells);
      if (title == null) continue;
      found.add(
        _Found(
          title: title,
          date: _dateOf(row, dates),
          fromAssessments: section == _Section.assessments,
        ),
      );
    }

    return [
      for (final activity in _merge(found))
        SuggestedActivity(
          type: _typeOf(activity.title),
          title: _shorten(activity.title),
          date: activity.date,
          otherDates: activity.otherDates..sort(),
        ),
    ];
  }

  _Section? _sectionOf(String row) {
    final text = plainText(row);
    if (_assessmentsHeader.hasMatch(text)) return _Section.assessments;
    if (_scheduleHeader.hasMatch(text)) return _Section.schedule;
    if (_otherHeader.hasMatch(text)) return _Section.other;
    return null;
  }

  /// Every row of the assessments table is an activity, named by its first
  /// cell.
  String? _assessmentTitle(List<String> cells, List<String> rows, int index) {
    final title =
        cells.where((cell) => _isName(cell) && !_isMark(cell)).firstOrNull ??
        _titleAround(rows, index);
    if (title == null || _notActivity.hasMatch(plainText(title))) return null;
    return title;
  }

  /// A row of the class schedule is an activity when it says so, either in its
  /// words or with an "Avaliação" mark in a column of its own.
  String? _scheduleTitle(List<String> cells) {
    final named = [
      for (final cell in cells)
        if (_isName(cell) && !_isMark(cell)) cell,
    ];
    final title =
        named
            .where((cell) => _activityWords.hasMatch(plainText(cell)))
            .firstOrNull ??
        (cells.any(_isMark) ? named.firstOrNull : null);
    if (title == null || _notActivity.hasMatch(plainText(title))) return null;
    return title;
  }

  /// A name spanning several lines is printed beside the middle of its row,
  /// with the row's date: "Atividade prática – 1, 2, 3," / "1   30/09" /
  /// "4 e 5".
  String? _titleAround(List<String> rows, int index) {
    if (index == 0) return null;
    final above = rows[index - 1];
    if (_numericDate.hasMatch(above) || _sectionOf(above) != null) return null;
    final aboveCells = _cells(above);
    if (aboveCells.length != 1 || !_hasWords(aboveCells.single)) return null;

    var title = aboveCells.single;
    if (index + 1 < rows.length) {
      final below = rows[index + 1];
      final belowCells = _cells(below);
      if (!_numericDate.hasMatch(below) &&
          belowCells.length == 1 &&
          !_hasWords(below)) {
        title = '$title ${belowCells.single}';
      }
    }
    return _cleanCell(title);
  }

  /// The row split into cells, without its dates and without the cells that
  /// never name an activity.
  List<String> _cellsWithoutDates(String row, List<_DateMatch> dates) {
    final buffer = StringBuffer();
    var last = 0;
    for (final date in dates) {
      buffer
        ..write(row.substring(last, date.start))
        ..write('   ');
      last = date.end;
    }
    buffer.write(row.substring(last));

    return [
      for (final cell in _cells(buffer.toString()))
        if (_cleanCell(cell) case final cleaned when cleaned.isNotEmpty)
          if (!_noiseCell.hasMatch(plainText(cleaned)) ||
              plainText(cleaned) == 'avaliacao')
            cleaned,
    ];
  }

  String _cleanCell(String cell) {
    var text = cell
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        // "conceitos , princípios" from PDFs that space out punctuation.
        .replaceAllMapped(RegExp(r'\s+([,.;:!?)])'), (match) => match[1]!)
        .replaceAllMapped(RegExp(r'([(])\s+'), (match) => match[1]!);
    while (true) {
      final stripped = text.replaceFirst(_leadingNoise, '');
      if (stripped == text) break;
      text = stripped;
    }
    return text.replaceFirst(RegExp(r'[\s.;,:\-–—]+$'), '');
  }

  /// The schedule wins over the assessments table: it is where professors
  /// write the plan class by class, and where a date changed during the
  /// semester most often lands.
  List<_Found> _merge(List<_Found> found) {
    final kept = <_Found>[];
    for (final activity in found.where((found) => !found.fromAssessments)) {
      // The same title on another date is another session, like a seminar
      // over two classes.
      if (!kept.any((other) => other.isSameAs(activity))) kept.add(activity);
    }

    for (final activity in found.where((found) => found.fromAssessments)) {
      final sameTitle = kept
          .where((other) => !other.fromAssessments && other.key == activity.key)
          .toList();
      if (sameTitle.length == 1) {
        final other = sameTitle.single;
        if (other.date != activity.date &&
            !other.otherDates.contains(activity.date)) {
          other.otherDates.add(activity.date);
        }
        continue;
      }
      if (sameTitle.any((other) => other.date == activity.date)) continue;

      // Named another way on the same day: "Ex. Especial" and "Exame especial".
      final kind = _mergeKindOf(activity.title);
      final sameDay = kept.any(
        (other) =>
            !other.fromAssessments &&
            other.date == activity.date &&
            _mergeKindOf(other.title) == kind,
      );
      if (sameDay || kept.any((other) => other.isSameAs(activity))) continue;
      kept.add(activity);
    }

    // Activities on the same day keep the syllabus's order.
    final ordered = kept.indexed.toList()
      ..sort((a, b) {
        final byDate = a.$2.date.compareTo(b.$2.date);
        return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
      });
    return [for (final (_, activity) in ordered) activity];
  }

  ActivityType _typeOf(String title) {
    final text = plainText(title);
    if (_examWords.hasMatch(text)) return ActivityType.exam;
    if (_listWords.hasMatch(text)) return ActivityType.exerciseList;
    if (_seminarWords.hasMatch(text)) return ActivityType.seminar;
    if (_presentationWords.hasMatch(text)) return ActivityType.presentation;
    return ActivityType.assignment;
  }

  /// Coarser than [_typeOf], to tell when two names are the same activity: what
  /// the table calls "Relatório final e apresentação", the schedule may call
  /// "Apresentação de trabalhos" or "Seminário".
  ActivityType _mergeKindOf(String title) => switch (_typeOf(title)) {
    ActivityType.seminar ||
    ActivityType.presentation => ActivityType.assignment,
    final type => type,
  };

  String _shorten(String title) {
    final text = _capitalize(title);
    if (text.length <= maxTitleLength) return text;
    final cut = text.substring(0, maxTitleLength - 1);
    final lastSpace = cut.lastIndexOf(' ');
    return '${lastSpace > 0 ? cut.substring(0, lastSpace) : cut}…';
  }

  // -------------------------------------------------------------------------

  List<String> _cells(String row) => [
    for (final cell in row.split(RegExp(r'\s{2,}')))
      if (cell.trim().isNotEmpty) cell.trim(),
  ];

  /// Whether [text] has a word, not only numbers and connectors like "4 e 5".
  bool _hasWords(String text) => _word.hasMatch(text);

  /// The column some schedules use to flag the classes with an assessment.
  bool _isMark(String cell) => plainText(cell) == 'avaliacao';

  /// Whether [cell] can name an activity: it has a word, or is as short as
  /// "P1".
  bool _isName(String cell) =>
      _hasWords(cell) || _activityWords.hasMatch(plainText(cell));

  static final _word = RegExp(r'\p{L}{3,}', unicode: true);

  bool _startsLowerCase(String text) {
    final first = text.substring(0, 1);
    return first != first.toUpperCase();
  }

  String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

// ---------------------------------------------------------------------------

typedef _DateMatch = ({DateTime date, int start, int end});

enum _Section { other, assessments, schedule }

class _Found {
  final String title;
  final DateTime date;
  final bool fromAssessments;
  final otherDates = <DateTime>[];

  _Found({
    required this.title,
    required this.date,
    required this.fromAssessments,
  });

  String get key => plainText(title);

  bool isSameAs(_Found other) => key == other.key && date == other.date;
}
