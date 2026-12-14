import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_draft.dart';
import 'package:semestrefacil/domain/syllabus/parsing/syllabus_parser.dart';

// The fixtures copy the layouts of real UFOP syllabi from 2026/2, as the PDF
// reader rebuilds them: table cells three spaces apart.

/// A table row.
String row(List<String> cells) => cells.join('   ');

final _today = DateTime(2026, 9, 1);

SyllabusDraft parse(List<String> lines, {String fileName = 'plano.pdf'}) {
  return SyllabusParser().parse(
    lines: lines,
    fileName: fileName,
    today: _today,
  );
}

/// "dd/mm type title", to compare whole lists at a glance.
List<String> summary(SyllabusDraft draft) => [
  for (final activity in draft.activities)
    '${activity.date.day}/${activity.date.month}/${activity.date.year} '
        '${activity.type.name} ${activity.title}',
];

void main() {
  // exemplos/plano-de-ensino-exemplo.pdf, the made-up syllabus for trying the
  // app. Its generator, exemplos/gerar_plano_exemplo.py, has the same rows.
  group('the sample syllabus', () {
    final lines = [
      'PLANO DE ENSINO FICTÍCIO',
      'Documento de exemplo para testar o SemestreFácil. Não é um plano de '
          'ensino real:',
      'a disciplina, o código, as datas e a turma foram inventados.',
      row(['Nome do Componente Curricular em português:', 'Código:']),
      row(['Programação Funcional', 'EXE101']),
      row(['Nome do Componente Curricular em inglês:', 'Turma:']),
      row(['Functional Programming', 'T01']),
      row(['Período letivo:', 'Carga horária:']),
      row(['2027/1', '60 horas']),
      'Atividades Avaliativas',
      row(['Descrição da avaliação', 'Peso (%)', 'Data', 'Conteúdo avaliado']),
      row(['Lista de exercícios 1', '10', '26/03/2027', 'Aulas 1 a 6']),
      row(['Prova 1', '25', '09/04/2027', 'Aulas 1 a 10']),
      row(['Trabalho prático', '25', '14/05/2027', 'Aulas 1 a 18']),
      row(['Prova 2', '30', '18/06/2027', 'Aulas 11 a 28']),
      row(['Participação', '10', 'Ao longo do semestre', 'Todas as aulas']),
      row(['Exame Especial', '100', '09/07/2027', 'Todo o conteúdo']),
      'Cronograma',
      row(['Aula', 'Data', 'Conteúdo previsto']),
      row(['1', '08/03/2027', 'Apresentação do plano de ensino']),
      row(['2', '10/03/2027', 'Funções puras e imutabilidade']),
      row([
        '5',
        '19/03/2027',
        'Funções de ordem superior: map, filter e reduce',
      ]),
      row(['7', '26/03/2027', 'Recursão sobre sequências']),
      row(['10', '09/04/2027', 'Prova 1']),
      row(['12', '16/04/2027', 'Tipos algébricos e casamento de padrões']),
      row(['15', '28/04/2027', 'Avaliação preguiçosa']),
      row(['17', '07/05/2027', 'Lista de exercícios 2']),
      row(['19', '14/05/2027', 'Trabalho prático']),
      row(['22', '26/05/2027', 'Mônadas e efeitos']),
      row(['25', '07/06/2027', 'Concorrência funcional']),
      row(['28', '16/06/2027', 'Prova 2']),
      row(['29', '23/06/2027', 'Revisão para o exame especial']),
      row(['30', '09/07/2027', 'Exame especial']),
      'Observação: datas sujeitas a mudança no decorrer do semestre.',
    ];

    test('finds the discipline', () {
      expect(parse(lines).disciplineName, 'Programação Funcional');
    });

    test('finds every dated activity, one only in the schedule', () {
      expect(summary(parse(lines)), [
        '26/3/2027 exerciseList Lista de exercícios 1',
        '9/4/2027 exam Prova 1',
        '7/5/2027 exerciseList Lista de exercícios 2',
        '14/5/2027 assignment Trabalho prático',
        '16/6/2027 exam Prova 2',
        '9/7/2027 exam Exame especial',
      ]);
    });

    test('keeps the date of the table that the schedule contradicts', () {
      final prova2 = parse(lines).activities
          .singleWhere((activity) => activity.title == 'Prova 2');
      expect(prova2.otherDates, [DateTime(2027, 6, 18)]);
    });
  });

  group('a schedule that marks the assessments in a column', () {
    final lines = [
      'UNIVERSIDADE FEDERAL DE OURO PRETO',
      'PLANO DE ENSINO',
      row(['Nome do Componente Curricular em português:', 'Código:']),
      row(['Engenharia de Software I', 'CSI485']),
      row(['Nome do Componente Curricular em inglês:', 'Turma:']),
      row(['Software Engineering I', 'EC-05']),
      'Data de aprovação na assembleia departamental: 29/07/26',
      'Metodologia: aulas expositivas, seminários , trabalhos e provas.',
      'Atividades Avaliativas',
      row(['Descrição da avaliação', 'Data', 'Conteúdo avaliado']),
      row(['Provas', '30', '-', 'Todo o conteúdo']),
      row(['Exame Especial', '100', '21/12', 'Todo o conteúdo do curso']),
      row(['Exame Especial Parcial', '-', '21/12', 'Conforme a atividade']),
      'Observações: sujeito a mudanças no decorrer do semestre.',
      'Planejamento das Aulas (sujeito a mudanças no decorrer do semestre)',
      row(['Semana', 'Data', 'Unidade', 'T/P', 'Descrição']),
      row(['1', '24/08', '-', 'T', 'Apresentação da disciplina']),
      row(['2', '31/08', '2', 'T', 'Processos de software']),
      row(['3', '07/09', '-', '-', '(não haverá aula)']),
      row(['3', '09/09', 'Avaliação', 'T', 'Projeto de Curso']),
      row(['6', '28/09', 'Avaliação', 'T', 'Prova 1']),
      row(['6', '30/09', 'Avaliação', 'T', 'Correção da Prova 1']),
      row(['9', '19/10', 'Avaliação', 'T', 'Seminário 1']),
      row(['9', '21/10', 'Avaliação', 'T', 'Seminário 1']),
      row(['17', '16/12', 'Avaliação', 'T', 'Avaliação dos projetos']),
      row(['18', '21/12', 'Avaliação', 'T', 'Exame especial']),
      row(['18', '23/12', 'Avaliação', 'T', 'Correção Exame Especial']),
      'Bibliografia básica:',
      'Valente, M. T. Engenharia de Software Moderna. 2020. Disponível em: https://engsoftmoderna.info/',
    ];

    test('finds the discipline', () {
      expect(parse(lines).disciplineName, 'Engenharia de Software I');
    });

    test('keeps the marked rows and skips corrections and classes', () {
      expect(summary(parse(lines)), [
        '9/9/2026 assignment Projeto de Curso',
        '28/9/2026 exam Prova 1',
        '19/10/2026 seminar Seminário 1',
        '21/10/2026 seminar Seminário 1',
        '16/12/2026 assignment Avaliação dos projetos',
        '21/12/2026 exam Exame especial',
      ]);
    });
  });

  group('an assessments table and a schedule that only name the classes', () {
    final lines = [
      row(['Nome do Componente Curricular em português:', 'Código:']),
      row(['Projeto Integrador I', 'CSI990']),
      row(['Nome do Componente Curricular em inglês:', 'Turma:']),
      'Data de aprovação na assembleia departamental:',
      '31/08/2026',
      'Atividades avaliativas:',
      row(['Descrição', 'Peso (%)', 'Data', 'Conteúdo avaliado']),
      row(['Diagnóstico do problema', '20', '16/11', 'Aulas 1 a 13']),
      row(['Proposta do projeto integrador', '20', '23/11', 'Aulas 1 a 14']),
      row(['Participação em fóruns', '20', 'Várias', 'Aulas 1 a 16']),
      row(['Relatório final e apresentação', '40', '04/12', 'Aulas 1 a 16']),
      row(['Ex. Especial', '100', '21/12', 'Aulas 1 a 18']),
      'Cronograma:',
      row(['Aula', 'Data', 'Conteúdo previsto']),
      row(['1', '24/08', 'Apresentação do plano de ensino']),
      row(['3', '07/09', 'Feriado nacional']),
      row(['5', '21/09', 'Atividade prática: mapeamento de problemas locais.']),
      row(['13', '16/11', 'Atividade prática: elaboração do diagnóstico.']),
      row(['16', '04/12', 'Apresentação de trabalhos']),
      row(['17', '14/12', 'Apresentação de trabalhos']),
      row(['18', '21/12', 'Exame especial']),
    ];

    test('takes every dated row of the table, and the schedule once', () {
      expect(summary(parse(lines)), [
        '16/11/2026 assignment Diagnóstico do problema',
        '23/11/2026 assignment Proposta do projeto integrador',
        '4/12/2026 presentation Apresentação de trabalhos',
        '14/12/2026 presentation Apresentação de trabalhos',
        '21/12/2026 exam Exame especial',
      ]);
    });
  });

  group('a syllabus that contradicts itself', () {
    final lines = [
      '25/08/2026 , 17:59   SEI/UFOP - 1145447 - Plano de Ensino',
      'Plano de Ensino ELT551 - MODELAGEM E ANÁLISE DE SISTEMAS LINEARES',
      'Nome do Componente Curricular em português: Modelagem',
      'e Análise de Sistemas Lineares',
      'Código: ELT551',
      'Atividades Avaliativas:',
      row(['Descrição da avaliação', 'Peso da avaliação (%)', 'Data']),
      row(['Prova 1', '25%', '12/ 10/2026', 'Aula 1 a Aula 11.']),
      row(['Prova 2', '30%', '06/11/2026', 'Aula 13 a Aula 21.']),
      row(['Roteiros', '15%', 'Ao longo do semestre.']),
      row(['Exame Especial Parcial/Total', '30% ou 100%', '18/12/2026']),
      'Planejamento das Aulas (sujeito a mudanças no decorrer do semestre)',
      row(['1 25/08/2026', 'Apresentação. Introdução à modelagem.']),
      row(['6   11/09/2026', 'Exercícios de revisão dos conteúdos 1 ao 5.']),
      row(['12 02/10/2026', 'Prova 1']),
      row(['22 06/11/2026', 'Prova 2.']),
      row(['33 18/12/2026', 'Exame Especial.']),
      'https://sei.ufop.br/sei/controlador.php?acao=documento_imprimir_web   2/3',
      'Documento assinado eletronicamente em 25/08/2026, com fundamento no '
          'Decreto nº 8.539, de 8 de outubro de 2015.',
    ];

    test('joins a name split over two lines', () {
      expect(
        parse(lines).disciplineName,
        'Modelagem e Análise de Sistemas Lineares',
      );
    });

    test('follows the schedule and keeps the other date to check', () {
      final draft = parse(lines);

      expect(summary(draft), [
        '2/10/2026 exam Prova 1',
        '6/11/2026 exam Prova 2',
        '18/12/2026 exam Exame Especial',
      ]);
      expect(draft.activities.first.otherDates, [DateTime(2026, 10, 12)]);
      expect(draft.activities[1].otherDates, isEmpty);
    });
  });

  test('reads a name spanning several lines of the table', () {
    final draft = parse([
      row(['Nome do Componente Curricular em português:', 'Código:']),
      row(['Análise Numérica', 'CSI012']),
      'Data de aprovação na assembleia departamental: XX/08/2026',
      row(['Descrição da avaliação', 'Peso da', 'Data', 'Conteúdo avaliado']),
      row(['Questionários', '17', 'N/A', 'Todo o conteúdo avaliado']),
      'Atividade prática – 1 , 2 , 3 ,',
      row(['1', '30/09']),
      '4 e 5',
      'Introdução, autovalores , autovetores e normas',
      row(['Prova 1', '25', '02/10']),
      'lineares e decomposição LU',
      'Recursos para as disciplinas: Internet.',
      'Cronograma:',
      row(['12', '02/10/26', 'Prova 1', 'Teórica']),
      row(['35', '16/12/26', 'Revisão da prova 3', 'Prática']),
    ]);

    expect(draft.disciplineName, 'Análise Numérica');
    expect(summary(draft), [
      '30/9/2026 exerciseList Atividade prática – 1, 2, 3, 4 e 5',
      '2/10/2026 exam Prova 1',
    ]);
  });

  test('finds no activity in a syllabus without dates', () {
    final draft = parse([
      row([
        'Nome do Componente Curricular em português: Introdução',
        'Código: CEA076 _ turma21',
      ]),
      'a Libras. (2026/2)',
      row([
        'Nome do Componente Curricular em inglês: Introduction to',
        'Turma: eletiva',
      ]),
      'Atividades Avaliativas:',
      'A avaliação será contínua, com no mínimo duas provas.',
      'Cronograma das aulas:',
    ]);

    expect(draft.disciplineName, 'Introdução a Libras');
    expect(draft.activities, isEmpty);
  });

  group('names the discipline', () {
    test('from a title in capitals', () {
      final draft = parse([
        'Plano de Ensino ELT551 - MODELAGEM E ANÁLISE DE SISTEMAS LINEARES II',
      ]);

      expect(
        draft.disciplineName,
        'Modelagem e Análise de Sistemas Lineares II',
      );
    });

    test('from a plain label', () {
      expect(parse(['Disciplina: Cálculo I']).disciplineName, 'Cálculo I');
    });

    test('after the file, when the text has no name', () {
      final draft = parse(['Prova 1: 10/09'], fileName: 'calculo_ii-2026.pdf');

      expect(draft.disciplineName, 'Calculo ii 2026');
    });
  });

  group('dates', () {
    test('outside any table, only next to an activity', () {
      final draft = parse([
        'Prova 1: 15 de setembro',
        'Lista 2 de exercícios   10/09 a 17/09',
        'Aula inaugural em 03/08',
      ]);

      expect(summary(draft), [
        '15/9/2026 exam Prova 1',
        '17/9/2026 exerciseList Lista 2 de exercícios',
      ]);
    });

    test('in the year the syllabus mentions most', () {
      final draft = parse([
        'Semestre 2027/1',
        'Cronograma:',
        row(['1', '15/03', 'Prova 1']),
      ]);

      expect(draft.activities.single.date, DateTime(2027, 3, 15));
    });

    test("in this year when the syllabus doesn't say", () {
      final draft = parse([
        'Cronograma:',
        row(['1', '15/03', 'Prova 1']),
      ]);

      expect(draft.activities.single.date, DateTime(_today.year, 3, 15));
    });

    test('only when they exist', () {
      final draft = parse([
        'Cronograma:',
        row(['1', '31/02', 'Prova 1']),
        row(['2', '29/02/2028', 'Prova 2']),
      ]);

      expect(summary(draft), ['29/2/2028 exam Prova 2']);
    });
  });

  test('shortens long titles at a word', () {
    final draft = parse([
      'Cronograma:',
      row([
        '1',
        '10/09',
        'Seminário: apresentação dos casos de extensão universitária em '
            'tecnologia da informação na região dos Inconfidentes',
      ]),
    ]);
    final title = draft.activities.single.title;

    expect(title.length, lessThanOrEqualTo(SyllabusParser.maxTitleLength));
    expect(
      title,
      'Seminário: apresentação dos casos de extensão universitária em '
      'tecnologia da…',
    );
  });

  test('tells the types of activity apart', () {
    final draft = parse([
      'Cronograma:',
      row(['1', '01/09', 'P1']),
      row(['2', '02/09', 'Teste rápido']),
      row(['3', '03/09', 'Lista 1']),
      row(['4', '04/09', 'Questionário 2']),
      row(['5', '05/09', 'Entrega do relatório']),
      row(['6', '06/09', 'Trabalho prático']),
      row(['7', '07/09', 'Seminário 1']),
      row(['8', '08/09', 'Apresentações dos trabalhos']),
      row(['9', '09/09', 'Entrega do trabalho e apresentação']),
    ]);

    expect(draft.activities.map((activity) => activity.type), [
      ActivityType.exam,
      ActivityType.exam,
      ActivityType.exerciseList,
      ActivityType.exerciseList,
      ActivityType.assignment,
      ActivityType.assignment,
      ActivityType.seminar,
      ActivityType.presentation,
      ActivityType.assignment,
    ]);
  });
}
