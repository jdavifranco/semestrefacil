// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a pt locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'pt';

  static String m0(count) =>
      "${Intl.plural(count, zero: 'Nenhuma atividade', one: '${count} atividade', other: '${count} atividades')}";

  static String m1(count) =>
      "${Intl.plural(count, zero: 'Nada pela frente', one: '${count} pela frente', other: '${count} pela frente')}";

  static String m2(title) =>
      "“${title}” vai sair da sua lista. Não dá para desfazer.";

  static String m3(count) => "Em ${count} dias";

  static String m4(title) => "Opções de ${title}";

  static String m5(count) =>
      "${Intl.plural(count, zero: 'Nenhuma data encontrada', one: '${count} data encontrada', other: '${count} datas encontradas')}";

  static String m6(percent) => "Lendo o plano… ${percent}%";

  static String m7(name) => "Remover ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activitiesAdd": MessageLookupByLibrary.simpleMessage("Nova atividade"),
    "activitiesAddSyllabus": MessageLookupByLibrary.simpleMessage(
      "Adicionar plano de ensino",
    ),
    "activitiesCollapse": MessageLookupByLibrary.simpleMessage(
      "Ocultar atividades",
    ),
    "activitiesCount": m0,
    "activitiesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Adicione o plano de ensino de uma disciplina para ver as provas e os trabalhos dela aqui.",
    ),
    "activitiesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Nenhuma atividade ainda",
    ),
    "activitiesExpand": MessageLookupByLibrary.simpleMessage(
      "Mostrar atividades",
    ),
    "activitiesFilterAll": MessageLookupByLibrary.simpleMessage("Todas"),
    "activitiesFilterExams": MessageLookupByLibrary.simpleMessage("Provas"),
    "activitiesFilterTasks": MessageLookupByLibrary.simpleMessage(
      "Trabalhos e listas",
    ),
    "activitiesNextDays": MessageLookupByLibrary.simpleMessage(
      "Próximos 7 dias",
    ),
    "activitiesNextUp": MessageLookupByLibrary.simpleMessage("A seguir"),
    "activitiesNoExams": MessageLookupByLibrary.simpleMessage(
      "Nenhuma prova por enquanto.",
    ),
    "activitiesNoTasks": MessageLookupByLibrary.simpleMessage(
      "Nenhum trabalho ou lista por enquanto.",
    ),
    "activitiesSectionUpcoming": m1,
    "activitiesTitle": MessageLookupByLibrary.simpleMessage("Atividades"),
    "activityDelete": MessageLookupByLibrary.simpleMessage("Excluir"),
    "activityDeleteMessage": m2,
    "activityDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Excluir atividade?",
    ),
    "activityDeleted": MessageLookupByLibrary.simpleMessage(
      "Atividade excluída.",
    ),
    "activityEdit": MessageLookupByLibrary.simpleMessage("Editar"),
    "activityFormDate": MessageLookupByLibrary.simpleMessage("Data"),
    "activityFormDateHint": MessageLookupByLibrary.simpleMessage(
      "Escolha a data",
    ),
    "activityFormDateRequired": MessageLookupByLibrary.simpleMessage(
      "Escolha a data.",
    ),
    "activityFormDiscipline": MessageLookupByLibrary.simpleMessage(
      "Disciplina",
    ),
    "activityFormDisciplineHint": MessageLookupByLibrary.simpleMessage(
      "Escolha a disciplina",
    ),
    "activityFormDisciplineRequired": MessageLookupByLibrary.simpleMessage(
      "Escolha a disciplina.",
    ),
    "activityFormEditTitle": MessageLookupByLibrary.simpleMessage(
      "Editar atividade",
    ),
    "activityFormName": MessageLookupByLibrary.simpleMessage("Título"),
    "activityFormNameHint": MessageLookupByLibrary.simpleMessage(
      "Ex.: Prova 1: limites e derivadas",
    ),
    "activityFormNameRequired": MessageLookupByLibrary.simpleMessage(
      "Informe o título.",
    ),
    "activityFormNewTitle": MessageLookupByLibrary.simpleMessage(
      "Nova atividade",
    ),
    "activityFormSave": MessageLookupByLibrary.simpleMessage("Salvar"),
    "activityFormType": MessageLookupByLibrary.simpleMessage("Tipo"),
    "activityInDays": m3,
    "activityOptions": m4,
    "activityPast": MessageLookupByLibrary.simpleMessage("Já passou"),
    "activitySaved": MessageLookupByLibrary.simpleMessage("Atividade salva."),
    "activityToday": MessageLookupByLibrary.simpleMessage("Hoje"),
    "activityTomorrow": MessageLookupByLibrary.simpleMessage("Amanhã"),
    "activityTypeAssignment": MessageLookupByLibrary.simpleMessage("Trabalho"),
    "activityTypeExam": MessageLookupByLibrary.simpleMessage("Prova"),
    "activityTypeExerciseList": MessageLookupByLibrary.simpleMessage("Lista"),
    "appTitle": MessageLookupByLibrary.simpleMessage("SemestreFácil"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "homeAddSyllabus": MessageLookupByLibrary.simpleMessage(
      "Adicionar plano de ensino",
    ),
    "homeMessage": MessageLookupByLibrary.simpleMessage(
      "Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.",
    ),
    "homeSeeActivities": MessageLookupByLibrary.simpleMessage("Ver atividades"),
    "homeTitle": MessageLookupByLibrary.simpleMessage(
      "Seu semestre em um só lugar",
    ),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Algo deu errado. Tente novamente.",
    ),
    "syllabusDatesFound": m5,
    "syllabusFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível ler este PDF.",
    ),
    "syllabusOfficialNote": MessageLookupByLibrary.simpleMessage(
      "Confira as datas encontradas: o plano oficial e os avisos do professor prevalecem.",
    ),
    "syllabusPick": MessageLookupByLibrary.simpleMessage("Escolher PDF"),
    "syllabusPickAnother": MessageLookupByLibrary.simpleMessage(
      "Adicionar outro PDF",
    ),
    "syllabusPickMessage": MessageLookupByLibrary.simpleMessage(
      "Um plano de ensino por disciplina. Vamos procurar as datas de provas e trabalhos em cada um.",
    ),
    "syllabusPickTitle": MessageLookupByLibrary.simpleMessage(
      "Adicione os PDFs do semestre",
    ),
    "syllabusPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Os PDFs ficam só neste aparelho, para seu uso pessoal.",
    ),
    "syllabusReading": m6,
    "syllabusRemove": m7,
    "syllabusSeeActivities": MessageLookupByLibrary.simpleMessage(
      "Ver atividades",
    ),
    "syllabusTitle": MessageLookupByLibrary.simpleMessage("Planos de ensino"),
    "syllabusWaiting": MessageLookupByLibrary.simpleMessage(
      "Aguarde a leitura…",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Tentar novamente"),
  };
}
