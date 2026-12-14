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

  static String m5(color) =>
      "${Intl.select(color, {'green': 'Verde', 'blue': 'Azul', 'red': 'Vermelho', 'purple': 'Roxo', 'amber': 'Âmbar', 'other': 'Azul-petróleo'})}";

  static String m6(count) =>
      "${Intl.plural(count, zero: 'A disciplina vai sair da sua lista. Não dá para desfazer.', one: 'A disciplina e a atividade dela vão sair da sua lista. Não dá para desfazer.', other: 'A disciplina e as ${count} atividades dela vão sair da sua lista. Não dá para desfazer.')}";

  static String m7(count) =>
      "${Intl.plural(count, one: 'A foto dela também vai ser excluída.', other: 'As ${count} fotos dela também vão ser excluídas.')}";

  static String m8(name) => "Excluir ${name}?";

  static String m9(name) => "Opções de ${name}";

  static String m10(index, count, day) => "Foto ${index} de ${count}, ${day}";

  static String m11(count) =>
      "${Intl.plural(count, one: 'Foto salva.', other: '${count} fotos salvas.')}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'Uma foto não informa quando foi tirada e ficou com a data de hoje. Abra a foto para mudar.', other: '${count} fotos não informam quando foram tiradas e ficaram com a data de hoje. Abra cada uma para mudar.')}";

  static String m13(count) =>
      "${Intl.plural(count, zero: 'Fotos', one: '${count} foto', other: '${count} fotos')}";

  static String m14(name) => "Fotos de ${name}";

  static String m15(first, last) => "${first} a ${last}";

  static String m16(count) => "${count} dias antes";

  static String m17(title, date, time) =>
      "Próximo lembrete: ${title}, ${date}, às ${time}. O Android pode atrasar o aviso em até uma hora.";

  static String m18(time) =>
      "O app avisa uma semana antes e na véspera, às ${time}. Dá para mudar depois.";

  static String m19(title) => "Corrigir ${title}";

  static String m20(title) => "Incluir ${title}";

  static String m21(dates) =>
      "O plano também cita ${dates}. Confira qual vale.";

  static String m22(count) =>
      "${Intl.plural(count, zero: 'Selecione uma atividade', one: 'Salvar ${count} atividade', other: 'Salvar ${count} atividades')}";

  static String m23(count, discipline) =>
      "${Intl.plural(count, one: '${count} atividade salva em ${discipline}.', other: '${count} atividades salvas em ${discipline}.')}";

  static String m24(selected, total) => "Selecionadas: ${selected} de ${total}";

  static String m25(count) =>
      "${Intl.plural(count, zero: 'Nenhuma data encontrada', one: '${count} data encontrada', other: '${count} datas encontradas')}";

  static String m26(percent) => "Lendo o plano… ${percent}%";

  static String m27(count, name) =>
      "${Intl.plural(count, one: '${count} data para conferir', other: '${count} datas para conferir')} em ${name}";

  static String m28(name) => "Remover ${name}";

  static String m29(count) =>
      "${Intl.plural(count, zero: 'Nenhuma atividade salva', one: '${count} atividade salva', other: '${count} atividades salvas')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activitiesAdd": MessageLookupByLibrary.simpleMessage("Nova atividade"),
    "activitiesAddSyllabus": MessageLookupByLibrary.simpleMessage(
      "Adicionar plano de ensino",
    ),
    "activitiesAllDisciplines": MessageLookupByLibrary.simpleMessage(
      "Todas as disciplinas",
    ),
    "activitiesCollapse": MessageLookupByLibrary.simpleMessage(
      "Ocultar atividades",
    ),
    "activitiesCount": m0,
    "activitiesExpand": MessageLookupByLibrary.simpleMessage(
      "Mostrar atividades",
    ),
    "activitiesFilterAll": MessageLookupByLibrary.simpleMessage("Todas"),
    "activitiesFilterDiscipline": MessageLookupByLibrary.simpleMessage(
      "Filtrar por disciplina",
    ),
    "activitiesFilterExams": MessageLookupByLibrary.simpleMessage("Provas"),
    "activitiesFilterTasks": MessageLookupByLibrary.simpleMessage(
      "Trabalhos e outros",
    ),
    "activitiesNextDays": MessageLookupByLibrary.simpleMessage(
      "Próximos 7 dias",
    ),
    "activitiesNextUp": MessageLookupByLibrary.simpleMessage("A seguir"),
    "activitiesNoExams": MessageLookupByLibrary.simpleMessage(
      "Nenhuma prova por enquanto.",
    ),
    "activitiesNoTasks": MessageLookupByLibrary.simpleMessage(
      "Nada além de provas por enquanto.",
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
    "activityFormNoDisciplines": MessageLookupByLibrary.simpleMessage(
      "Crie uma disciplina primeiro",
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
    "activityTypeOther": MessageLookupByLibrary.simpleMessage("Outro"),
    "activityTypePresentation": MessageLookupByLibrary.simpleMessage(
      "Apresentação",
    ),
    "activityTypeSeminar": MessageLookupByLibrary.simpleMessage("Seminário"),
    "appTitle": MessageLookupByLibrary.simpleMessage("SemestreFácil"),
    "calendarBackToToday": MessageLookupByLibrary.simpleMessage(
      "Voltar para hoje",
    ),
    "calendarEmptyDay": MessageLookupByLibrary.simpleMessage(
      "Nada marcado neste dia.",
    ),
    "calendarEmptyMonth": MessageLookupByLibrary.simpleMessage(
      "Nada marcado neste mês.",
    ),
    "calendarNextMonth": MessageLookupByLibrary.simpleMessage("Próximo mês"),
    "calendarPreviousMonth": MessageLookupByLibrary.simpleMessage(
      "Mês anterior",
    ),
    "calendarTitle": MessageLookupByLibrary.simpleMessage("Calendário"),
    "calendarWholeMonth": MessageLookupByLibrary.simpleMessage("Mês inteiro"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "disciplineColor": MessageLookupByLibrary.simpleMessage("Cor"),
    "disciplineColorName": m5,
    "disciplineCreate": MessageLookupByLibrary.simpleMessage(
      "Criar disciplina",
    ),
    "disciplineCreated": MessageLookupByLibrary.simpleMessage(
      "Disciplina criada.",
    ),
    "disciplineDelete": MessageLookupByLibrary.simpleMessage("Excluir"),
    "disciplineDeleteMessage": m6,
    "disciplineDeletePhotos": m7,
    "disciplineDeleteTitle": m8,
    "disciplineDeleted": MessageLookupByLibrary.simpleMessage(
      "Disciplina excluída.",
    ),
    "disciplineEdit": MessageLookupByLibrary.simpleMessage("Editar"),
    "disciplineName": MessageLookupByLibrary.simpleMessage("Nome"),
    "disciplineNameHint": MessageLookupByLibrary.simpleMessage(
      "Ex.: Cálculo Diferencial e Integral I",
    ),
    "disciplineNameInUse": MessageLookupByLibrary.simpleMessage(
      "Você já tem uma disciplina com esse nome.",
    ),
    "disciplineNameRequired": MessageLookupByLibrary.simpleMessage(
      "Informe o nome da disciplina.",
    ),
    "disciplineOptions": m9,
    "disciplineSave": MessageLookupByLibrary.simpleMessage("Salvar"),
    "disciplineSaved": MessageLookupByLibrary.simpleMessage(
      "Disciplina salva.",
    ),
    "disciplineSheetEditTitle": MessageLookupByLibrary.simpleMessage(
      "Editar disciplina",
    ),
    "disciplinesAdd": MessageLookupByLibrary.simpleMessage("Nova disciplina"),
    "disciplinesAddFromSyllabus": MessageLookupByLibrary.simpleMessage(
      "Importar o plano de ensino (PDF)",
    ),
    "disciplinesAddFromSyllabusHint": MessageLookupByLibrary.simpleMessage(
      "A disciplina é criada junto com as datas das provas e dos trabalhos.",
    ),
    "disciplinesAddManually": MessageLookupByLibrary.simpleMessage(
      "Criar sem plano de ensino",
    ),
    "disciplinesAddManuallyHint": MessageLookupByLibrary.simpleMessage(
      "Só o nome e a cor. As atividades você adiciona depois.",
    ),
    "disciplinesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Crie as disciplinas do semestre aqui, ou adicione um plano de ensino: a disciplina dele é criada junto com as datas.",
    ),
    "disciplinesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Nenhuma disciplina ainda",
    ),
    "disciplinesTitle": MessageLookupByLibrary.simpleMessage("Disciplinas"),
    "photoChangeDate": MessageLookupByLibrary.simpleMessage("Mudar data"),
    "photoDateChanged": MessageLookupByLibrary.simpleMessage("Data alterada."),
    "photoDelete": MessageLookupByLibrary.simpleMessage("Excluir"),
    "photoDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Ela vai sair do app. Não dá para desfazer.",
    ),
    "photoDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Excluir esta foto?",
    ),
    "photoDeleted": MessageLookupByLibrary.simpleMessage("Foto excluída."),
    "photoLabel": m10,
    "photoMissing": MessageLookupByLibrary.simpleMessage(
      "O arquivo desta foto não está mais no aparelho.",
    ),
    "photosAdded": m11,
    "photosAddedUndated": m12,
    "photosCount": m13,
    "photosEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Guarde aqui as fotos do quadro e dos materiais desta disciplina. Elas ficam separadas por data.",
    ),
    "photosEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Nenhuma foto ainda",
    ),
    "photosFilterAll": MessageLookupByLibrary.simpleMessage("Todas"),
    "photosFilterDay": MessageLookupByLibrary.simpleMessage("Um dia"),
    "photosFilterDayHint": MessageLookupByLibrary.simpleMessage(
      "Mostrar as fotos de um dia",
    ),
    "photosFilterPeriod": MessageLookupByLibrary.simpleMessage("Um período"),
    "photosFilterPeriodHint": MessageLookupByLibrary.simpleMessage(
      "Mostrar as fotos de um período",
    ),
    "photosNoneInPeriod": MessageLookupByLibrary.simpleMessage(
      "Nenhuma foto neste período.",
    ),
    "photosOfDiscipline": m14,
    "photosPeriod": m15,
    "photosPick": MessageLookupByLibrary.simpleMessage("Galeria"),
    "photosTake": MessageLookupByLibrary.simpleMessage("Tirar foto"),
    "photosTitle": MessageLookupByLibrary.simpleMessage("Fotos"),
    "remindersBlockedMessage": MessageLookupByLibrary.simpleMessage(
      "As notificações do SemestreFácil estão desligadas no celular. Sem elas, nenhum lembrete chega.",
    ),
    "remindersBlockedTitle": MessageLookupByLibrary.simpleMessage(
      "Os lembretes estão bloqueados",
    ),
    "remindersFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível agendar os lembretes. Feche o app e abra de novo.",
    ),
    "remindersLeadDayBefore": MessageLookupByLibrary.simpleMessage(
      "Na véspera",
    ),
    "remindersLeadDays": m16,
    "remindersLeadSameDay": MessageLookupByLibrary.simpleMessage("No dia"),
    "remindersLeadWeek": MessageLookupByLibrary.simpleMessage(
      "Uma semana antes",
    ),
    "remindersNext": m17,
    "remindersNone": MessageLookupByLibrary.simpleMessage(
      "Nenhum lembrete pela frente. Eles são criados sozinhos quando você cadastra atividades.",
    ),
    "remindersNotNow": MessageLookupByLibrary.simpleMessage("Agora não"),
    "remindersOfferMessage": m18,
    "remindersOfferTitle": MessageLookupByLibrary.simpleMessage(
      "Quer receber lembretes das provas e entregas?",
    ),
    "remindersOpenSettings": MessageLookupByLibrary.simpleMessage(
      "Abrir configurações",
    ),
    "remindersSwitch": MessageLookupByLibrary.simpleMessage(
      "Receber lembretes",
    ),
    "remindersSwitchHint": MessageLookupByLibrary.simpleMessage(
      "Notificações antes das provas, dos trabalhos e das outras atividades.",
    ),
    "remindersTime": MessageLookupByLibrary.simpleMessage("Horário"),
    "remindersTitle": MessageLookupByLibrary.simpleMessage("Lembretes"),
    "remindersTurnOn": MessageLookupByLibrary.simpleMessage("Ativar lembretes"),
    "remindersWhen": MessageLookupByLibrary.simpleMessage("Quando avisar"),
    "reviewDiscipline": MessageLookupByLibrary.simpleMessage("Disciplina"),
    "reviewDisciplineExisting": MessageLookupByLibrary.simpleMessage(
      "Você já tem essa disciplina. As atividades vão entrar nela.",
    ),
    "reviewDisciplineRequired": MessageLookupByLibrary.simpleMessage(
      "Informe a disciplina.",
    ),
    "reviewEdit": m19,
    "reviewEditDone": MessageLookupByLibrary.simpleMessage("Pronto"),
    "reviewEditTitle": MessageLookupByLibrary.simpleMessage(
      "Corrigir atividade",
    ),
    "reviewInclude": m20,
    "reviewIntro": MessageLookupByLibrary.simpleMessage(
      "Confira com o plano de ensino. Desmarque o que não quiser salvar e toque em uma atividade para corrigir.",
    ),
    "reviewOtherDates": m21,
    "reviewSave": m22,
    "reviewSaved": m23,
    "reviewSelectedCount": m24,
    "reviewTitle": MessageLookupByLibrary.simpleMessage("Revisar datas"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Algo deu errado. Tente novamente.",
    ),
    "syllabusDatesFound": m25,
    "syllabusFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível ler este PDF.",
    ),
    "syllabusNoDatesHint": MessageLookupByLibrary.simpleMessage(
      "Se o PDF for uma foto ou digitalização, cadastre as datas à mão.",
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
    "syllabusReading": m26,
    "syllabusReadyToReview": m27,
    "syllabusRemove": m28,
    "syllabusReview": MessageLookupByLibrary.simpleMessage("Revisar e salvar"),
    "syllabusSaved": m29,
    "syllabusSeeActivities": MessageLookupByLibrary.simpleMessage(
      "Ver atividades",
    ),
    "syllabusTitle": MessageLookupByLibrary.simpleMessage("Planos de ensino"),
    "syllabusWaiting": MessageLookupByLibrary.simpleMessage(
      "Aguarde a leitura…",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Tentar novamente"),
    "welcomeMessage": MessageLookupByLibrary.simpleMessage(
      "Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.",
    ),
    "welcomeTitle": MessageLookupByLibrary.simpleMessage(
      "Seu semestre em um só lugar",
    ),
  };
}
