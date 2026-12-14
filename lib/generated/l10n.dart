// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `SemestreFácil`
  String get appTitle {
    return Intl.message('SemestreFácil', name: 'appTitle', desc: '', args: []);
  }

  /// `Tentar novamente`
  String get tryAgain {
    return Intl.message(
      'Tentar novamente',
      name: 'tryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Cancelar`
  String get cancel {
    return Intl.message('Cancelar', name: 'cancel', desc: '', args: []);
  }

  /// `Algo deu errado. Tente novamente.`
  String get somethingWentWrong {
    return Intl.message(
      'Algo deu errado. Tente novamente.',
      name: 'somethingWentWrong',
      desc: '',
      args: [],
    );
  }

  /// `Seu semestre em um só lugar`
  String get welcomeTitle {
    return Intl.message(
      'Seu semestre em um só lugar',
      name: 'welcomeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.`
  String get welcomeMessage {
    return Intl.message(
      'Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.',
      name: 'welcomeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Atividades`
  String get activitiesTitle {
    return Intl.message(
      'Atividades',
      name: 'activitiesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Nova atividade`
  String get activitiesAdd {
    return Intl.message(
      'Nova atividade',
      name: 'activitiesAdd',
      desc: '',
      args: [],
    );
  }

  /// `Adicionar plano de ensino`
  String get activitiesAddSyllabus {
    return Intl.message(
      'Adicionar plano de ensino',
      name: 'activitiesAddSyllabus',
      desc: '',
      args: [],
    );
  }

  /// `Próximos 7 dias`
  String get activitiesNextDays {
    return Intl.message(
      'Próximos 7 dias',
      name: 'activitiesNextDays',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Nenhuma atividade} one{{count} atividade} other{{count} atividades}}`
  String activitiesCount(int count) {
    return Intl.plural(
      count,
      zero: 'Nenhuma atividade',
      one: '$count atividade',
      other: '$count atividades',
      name: 'activitiesCount',
      desc: '',
      args: [count],
    );
  }

  /// `A seguir`
  String get activitiesNextUp {
    return Intl.message(
      'A seguir',
      name: 'activitiesNextUp',
      desc: '',
      args: [],
    );
  }

  /// `Todas`
  String get activitiesFilterAll {
    return Intl.message(
      'Todas',
      name: 'activitiesFilterAll',
      desc: '',
      args: [],
    );
  }

  /// `Provas`
  String get activitiesFilterExams {
    return Intl.message(
      'Provas',
      name: 'activitiesFilterExams',
      desc: '',
      args: [],
    );
  }

  /// `Trabalhos e outros`
  String get activitiesFilterTasks {
    return Intl.message(
      'Trabalhos e outros',
      name: 'activitiesFilterTasks',
      desc: '',
      args: [],
    );
  }

  /// `Filtrar por disciplina`
  String get activitiesFilterDiscipline {
    return Intl.message(
      'Filtrar por disciplina',
      name: 'activitiesFilterDiscipline',
      desc: '',
      args: [],
    );
  }

  /// `Todas as disciplinas`
  String get activitiesAllDisciplines {
    return Intl.message(
      'Todas as disciplinas',
      name: 'activitiesAllDisciplines',
      desc: '',
      args: [],
    );
  }

  /// `Nenhuma prova por enquanto.`
  String get activitiesNoExams {
    return Intl.message(
      'Nenhuma prova por enquanto.',
      name: 'activitiesNoExams',
      desc: '',
      args: [],
    );
  }

  /// `Nada além de provas por enquanto.`
  String get activitiesNoTasks {
    return Intl.message(
      'Nada além de provas por enquanto.',
      name: 'activitiesNoTasks',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Nada pela frente} one{{count} pela frente} other{{count} pela frente}}`
  String activitiesSectionUpcoming(int count) {
    return Intl.plural(
      count,
      zero: 'Nada pela frente',
      one: '$count pela frente',
      other: '$count pela frente',
      name: 'activitiesSectionUpcoming',
      desc: '',
      args: [count],
    );
  }

  /// `Mostrar atividades`
  String get activitiesExpand {
    return Intl.message(
      'Mostrar atividades',
      name: 'activitiesExpand',
      desc: '',
      args: [],
    );
  }

  /// `Ocultar atividades`
  String get activitiesCollapse {
    return Intl.message(
      'Ocultar atividades',
      name: 'activitiesCollapse',
      desc: '',
      args: [],
    );
  }

  /// `Prova`
  String get activityTypeExam {
    return Intl.message('Prova', name: 'activityTypeExam', desc: '', args: []);
  }

  /// `Trabalho`
  String get activityTypeAssignment {
    return Intl.message(
      'Trabalho',
      name: 'activityTypeAssignment',
      desc: '',
      args: [],
    );
  }

  /// `Lista`
  String get activityTypeExerciseList {
    return Intl.message(
      'Lista',
      name: 'activityTypeExerciseList',
      desc: '',
      args: [],
    );
  }

  /// `Seminário`
  String get activityTypeSeminar {
    return Intl.message(
      'Seminário',
      name: 'activityTypeSeminar',
      desc: '',
      args: [],
    );
  }

  /// `Apresentação`
  String get activityTypePresentation {
    return Intl.message(
      'Apresentação',
      name: 'activityTypePresentation',
      desc: '',
      args: [],
    );
  }

  /// `Outro`
  String get activityTypeOther {
    return Intl.message('Outro', name: 'activityTypeOther', desc: '', args: []);
  }

  /// `Hoje`
  String get activityToday {
    return Intl.message('Hoje', name: 'activityToday', desc: '', args: []);
  }

  /// `Amanhã`
  String get activityTomorrow {
    return Intl.message('Amanhã', name: 'activityTomorrow', desc: '', args: []);
  }

  /// `Em {count} dias`
  String activityInDays(int count) {
    return Intl.message(
      'Em $count dias',
      name: 'activityInDays',
      desc: '',
      args: [count],
    );
  }

  /// `Já passou`
  String get activityPast {
    return Intl.message('Já passou', name: 'activityPast', desc: '', args: []);
  }

  /// `Opções de {title}`
  String activityOptions(String title) {
    return Intl.message(
      'Opções de $title',
      name: 'activityOptions',
      desc: '',
      args: [title],
    );
  }

  /// `Editar`
  String get activityEdit {
    return Intl.message('Editar', name: 'activityEdit', desc: '', args: []);
  }

  /// `Excluir`
  String get activityDelete {
    return Intl.message('Excluir', name: 'activityDelete', desc: '', args: []);
  }

  /// `Excluir atividade?`
  String get activityDeleteTitle {
    return Intl.message(
      'Excluir atividade?',
      name: 'activityDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `“{title}” vai sair da sua lista. Não dá para desfazer.`
  String activityDeleteMessage(String title) {
    return Intl.message(
      '“$title” vai sair da sua lista. Não dá para desfazer.',
      name: 'activityDeleteMessage',
      desc: '',
      args: [title],
    );
  }

  /// `Atividade excluída.`
  String get activityDeleted {
    return Intl.message(
      'Atividade excluída.',
      name: 'activityDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Atividade salva.`
  String get activitySaved {
    return Intl.message(
      'Atividade salva.',
      name: 'activitySaved',
      desc: '',
      args: [],
    );
  }

  /// `Lembretes`
  String get remindersTitle {
    return Intl.message(
      'Lembretes',
      name: 'remindersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Quer receber lembretes das provas e entregas?`
  String get remindersOfferTitle {
    return Intl.message(
      'Quer receber lembretes das provas e entregas?',
      name: 'remindersOfferTitle',
      desc: '',
      args: [],
    );
  }

  /// `O app avisa uma semana antes e na véspera, às {time}. Dá para mudar depois.`
  String remindersOfferMessage(String time) {
    return Intl.message(
      'O app avisa uma semana antes e na véspera, às $time. Dá para mudar depois.',
      name: 'remindersOfferMessage',
      desc: '',
      args: [time],
    );
  }

  /// `Ativar lembretes`
  String get remindersTurnOn {
    return Intl.message(
      'Ativar lembretes',
      name: 'remindersTurnOn',
      desc: '',
      args: [],
    );
  }

  /// `Agora não`
  String get remindersNotNow {
    return Intl.message(
      'Agora não',
      name: 'remindersNotNow',
      desc: '',
      args: [],
    );
  }

  /// `Os lembretes estão bloqueados`
  String get remindersBlockedTitle {
    return Intl.message(
      'Os lembretes estão bloqueados',
      name: 'remindersBlockedTitle',
      desc: '',
      args: [],
    );
  }

  /// `As notificações do SemestreFácil estão desligadas no celular. Sem elas, nenhum lembrete chega.`
  String get remindersBlockedMessage {
    return Intl.message(
      'As notificações do SemestreFácil estão desligadas no celular. Sem elas, nenhum lembrete chega.',
      name: 'remindersBlockedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Abrir configurações`
  String get remindersOpenSettings {
    return Intl.message(
      'Abrir configurações',
      name: 'remindersOpenSettings',
      desc: '',
      args: [],
    );
  }

  /// `Receber lembretes`
  String get remindersSwitch {
    return Intl.message(
      'Receber lembretes',
      name: 'remindersSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Notificações antes das provas, dos trabalhos e das outras atividades.`
  String get remindersSwitchHint {
    return Intl.message(
      'Notificações antes das provas, dos trabalhos e das outras atividades.',
      name: 'remindersSwitchHint',
      desc: '',
      args: [],
    );
  }

  /// `Quando avisar`
  String get remindersWhen {
    return Intl.message(
      'Quando avisar',
      name: 'remindersWhen',
      desc: '',
      args: [],
    );
  }

  /// `Uma semana antes`
  String get remindersLeadWeek {
    return Intl.message(
      'Uma semana antes',
      name: 'remindersLeadWeek',
      desc: '',
      args: [],
    );
  }

  /// `{count} dias antes`
  String remindersLeadDays(int count) {
    return Intl.message(
      '$count dias antes',
      name: 'remindersLeadDays',
      desc: '',
      args: [count],
    );
  }

  /// `Na véspera`
  String get remindersLeadDayBefore {
    return Intl.message(
      'Na véspera',
      name: 'remindersLeadDayBefore',
      desc: '',
      args: [],
    );
  }

  /// `No dia`
  String get remindersLeadSameDay {
    return Intl.message(
      'No dia',
      name: 'remindersLeadSameDay',
      desc: '',
      args: [],
    );
  }

  /// `Horário`
  String get remindersTime {
    return Intl.message('Horário', name: 'remindersTime', desc: '', args: []);
  }

  /// `Próximo lembrete: {title}, {date}, às {time}. O Android pode atrasar o aviso em até uma hora.`
  String remindersNext(String title, String date, String time) {
    return Intl.message(
      'Próximo lembrete: $title, $date, às $time. O Android pode atrasar o aviso em até uma hora.',
      name: 'remindersNext',
      desc: '',
      args: [title, date, time],
    );
  }

  /// `Nenhum lembrete pela frente. Eles são criados sozinhos quando você cadastra atividades.`
  String get remindersNone {
    return Intl.message(
      'Nenhum lembrete pela frente. Eles são criados sozinhos quando você cadastra atividades.',
      name: 'remindersNone',
      desc: '',
      args: [],
    );
  }

  /// `Não foi possível agendar os lembretes. Feche o app e abra de novo.`
  String get remindersFailed {
    return Intl.message(
      'Não foi possível agendar os lembretes. Feche o app e abra de novo.',
      name: 'remindersFailed',
      desc: '',
      args: [],
    );
  }

  /// `Calendário`
  String get calendarTitle {
    return Intl.message(
      'Calendário',
      name: 'calendarTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mês anterior`
  String get calendarPreviousMonth {
    return Intl.message(
      'Mês anterior',
      name: 'calendarPreviousMonth',
      desc: '',
      args: [],
    );
  }

  /// `Próximo mês`
  String get calendarNextMonth {
    return Intl.message(
      'Próximo mês',
      name: 'calendarNextMonth',
      desc: '',
      args: [],
    );
  }

  /// `Voltar para hoje`
  String get calendarBackToToday {
    return Intl.message(
      'Voltar para hoje',
      name: 'calendarBackToToday',
      desc: '',
      args: [],
    );
  }

  /// `Mês inteiro`
  String get calendarWholeMonth {
    return Intl.message(
      'Mês inteiro',
      name: 'calendarWholeMonth',
      desc: '',
      args: [],
    );
  }

  /// `Nada marcado neste mês.`
  String get calendarEmptyMonth {
    return Intl.message(
      'Nada marcado neste mês.',
      name: 'calendarEmptyMonth',
      desc: '',
      args: [],
    );
  }

  /// `Nada marcado neste dia.`
  String get calendarEmptyDay {
    return Intl.message(
      'Nada marcado neste dia.',
      name: 'calendarEmptyDay',
      desc: '',
      args: [],
    );
  }

  /// `Nova atividade`
  String get activityFormNewTitle {
    return Intl.message(
      'Nova atividade',
      name: 'activityFormNewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Editar atividade`
  String get activityFormEditTitle {
    return Intl.message(
      'Editar atividade',
      name: 'activityFormEditTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tipo`
  String get activityFormType {
    return Intl.message('Tipo', name: 'activityFormType', desc: '', args: []);
  }

  /// `Título`
  String get activityFormName {
    return Intl.message('Título', name: 'activityFormName', desc: '', args: []);
  }

  /// `Ex.: Prova 1: limites e derivadas`
  String get activityFormNameHint {
    return Intl.message(
      'Ex.: Prova 1: limites e derivadas',
      name: 'activityFormNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Informe o título.`
  String get activityFormNameRequired {
    return Intl.message(
      'Informe o título.',
      name: 'activityFormNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Disciplina`
  String get activityFormDiscipline {
    return Intl.message(
      'Disciplina',
      name: 'activityFormDiscipline',
      desc: '',
      args: [],
    );
  }

  /// `Escolha a disciplina`
  String get activityFormDisciplineHint {
    return Intl.message(
      'Escolha a disciplina',
      name: 'activityFormDisciplineHint',
      desc: '',
      args: [],
    );
  }

  /// `Escolha a disciplina.`
  String get activityFormDisciplineRequired {
    return Intl.message(
      'Escolha a disciplina.',
      name: 'activityFormDisciplineRequired',
      desc: '',
      args: [],
    );
  }

  /// `Data`
  String get activityFormDate {
    return Intl.message('Data', name: 'activityFormDate', desc: '', args: []);
  }

  /// `Escolha a data`
  String get activityFormDateHint {
    return Intl.message(
      'Escolha a data',
      name: 'activityFormDateHint',
      desc: '',
      args: [],
    );
  }

  /// `Escolha a data.`
  String get activityFormDateRequired {
    return Intl.message(
      'Escolha a data.',
      name: 'activityFormDateRequired',
      desc: '',
      args: [],
    );
  }

  /// `Salvar`
  String get activityFormSave {
    return Intl.message('Salvar', name: 'activityFormSave', desc: '', args: []);
  }

  /// `Crie uma disciplina primeiro`
  String get activityFormNoDisciplines {
    return Intl.message(
      'Crie uma disciplina primeiro',
      name: 'activityFormNoDisciplines',
      desc: '',
      args: [],
    );
  }

  /// `Planos de ensino`
  String get syllabusTitle {
    return Intl.message(
      'Planos de ensino',
      name: 'syllabusTitle',
      desc: '',
      args: [],
    );
  }

  /// `Adicione os PDFs do semestre`
  String get syllabusPickTitle {
    return Intl.message(
      'Adicione os PDFs do semestre',
      name: 'syllabusPickTitle',
      desc: '',
      args: [],
    );
  }

  /// `Um plano de ensino por disciplina. Vamos procurar as datas de provas e trabalhos em cada um.`
  String get syllabusPickMessage {
    return Intl.message(
      'Um plano de ensino por disciplina. Vamos procurar as datas de provas e trabalhos em cada um.',
      name: 'syllabusPickMessage',
      desc: '',
      args: [],
    );
  }

  /// `Escolher PDF`
  String get syllabusPick {
    return Intl.message(
      'Escolher PDF',
      name: 'syllabusPick',
      desc: '',
      args: [],
    );
  }

  /// `Adicionar outro PDF`
  String get syllabusPickAnother {
    return Intl.message(
      'Adicionar outro PDF',
      name: 'syllabusPickAnother',
      desc: '',
      args: [],
    );
  }

  /// `Aguarde a leitura…`
  String get syllabusWaiting {
    return Intl.message(
      'Aguarde a leitura…',
      name: 'syllabusWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Ver atividades`
  String get syllabusSeeActivities {
    return Intl.message(
      'Ver atividades',
      name: 'syllabusSeeActivities',
      desc: '',
      args: [],
    );
  }

  /// `Lendo o plano… {percent}%`
  String syllabusReading(int percent) {
    return Intl.message(
      'Lendo o plano… $percent%',
      name: 'syllabusReading',
      desc: '',
      args: [percent],
    );
  }

  /// `{count, plural, =0{Nenhuma data encontrada} one{{count} data encontrada} other{{count} datas encontradas}}`
  String syllabusDatesFound(int count) {
    return Intl.plural(
      count,
      zero: 'Nenhuma data encontrada',
      one: '$count data encontrada',
      other: '$count datas encontradas',
      name: 'syllabusDatesFound',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} data para conferir} other{{count} datas para conferir}} em {name}`
  String syllabusReadyToReview(int count, String name) {
    return Intl.message(
      '${Intl.plural(count, one: '$count data para conferir', other: '$count datas para conferir')} em $name',
      name: 'syllabusReadyToReview',
      desc: '',
      args: [count, name],
    );
  }

  /// `Não foi possível ler este PDF.`
  String get syllabusFailed {
    return Intl.message(
      'Não foi possível ler este PDF.',
      name: 'syllabusFailed',
      desc: '',
      args: [],
    );
  }

  /// `Remover {name}`
  String syllabusRemove(String name) {
    return Intl.message(
      'Remover $name',
      name: 'syllabusRemove',
      desc: '',
      args: [name],
    );
  }

  /// `Os PDFs ficam só neste aparelho, para seu uso pessoal.`
  String get syllabusPrivacyNote {
    return Intl.message(
      'Os PDFs ficam só neste aparelho, para seu uso pessoal.',
      name: 'syllabusPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `Confira as datas encontradas: o plano oficial e os avisos do professor prevalecem.`
  String get syllabusOfficialNote {
    return Intl.message(
      'Confira as datas encontradas: o plano oficial e os avisos do professor prevalecem.',
      name: 'syllabusOfficialNote',
      desc: '',
      args: [],
    );
  }

  /// `Revisar e salvar`
  String get syllabusReview {
    return Intl.message(
      'Revisar e salvar',
      name: 'syllabusReview',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Nenhuma atividade salva} one{{count} atividade salva} other{{count} atividades salvas}}`
  String syllabusSaved(int count) {
    return Intl.plural(
      count,
      zero: 'Nenhuma atividade salva',
      one: '$count atividade salva',
      other: '$count atividades salvas',
      name: 'syllabusSaved',
      desc: '',
      args: [count],
    );
  }

  /// `Se o PDF for uma foto ou digitalização, cadastre as datas à mão.`
  String get syllabusNoDatesHint {
    return Intl.message(
      'Se o PDF for uma foto ou digitalização, cadastre as datas à mão.',
      name: 'syllabusNoDatesHint',
      desc: '',
      args: [],
    );
  }

  /// `Revisar datas`
  String get reviewTitle {
    return Intl.message(
      'Revisar datas',
      name: 'reviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Confira com o plano de ensino. Desmarque o que não quiser salvar e toque em uma atividade para corrigir.`
  String get reviewIntro {
    return Intl.message(
      'Confira com o plano de ensino. Desmarque o que não quiser salvar e toque em uma atividade para corrigir.',
      name: 'reviewIntro',
      desc: '',
      args: [],
    );
  }

  /// `Disciplina`
  String get reviewDiscipline {
    return Intl.message(
      'Disciplina',
      name: 'reviewDiscipline',
      desc: '',
      args: [],
    );
  }

  /// `Informe a disciplina.`
  String get reviewDisciplineRequired {
    return Intl.message(
      'Informe a disciplina.',
      name: 'reviewDisciplineRequired',
      desc: '',
      args: [],
    );
  }

  /// `Você já tem essa disciplina. As atividades vão entrar nela.`
  String get reviewDisciplineExisting {
    return Intl.message(
      'Você já tem essa disciplina. As atividades vão entrar nela.',
      name: 'reviewDisciplineExisting',
      desc: '',
      args: [],
    );
  }

  /// `Selecionadas: {selected} de {total}`
  String reviewSelectedCount(int selected, int total) {
    return Intl.message(
      'Selecionadas: $selected de $total',
      name: 'reviewSelectedCount',
      desc: '',
      args: [selected, total],
    );
  }

  /// `O plano também cita {dates}. Confira qual vale.`
  String reviewOtherDates(String dates) {
    return Intl.message(
      'O plano também cita $dates. Confira qual vale.',
      name: 'reviewOtherDates',
      desc: '',
      args: [dates],
    );
  }

  /// `{count, plural, =0{Selecione uma atividade} one{Salvar {count} atividade} other{Salvar {count} atividades}}`
  String reviewSave(int count) {
    return Intl.plural(
      count,
      zero: 'Selecione uma atividade',
      one: 'Salvar $count atividade',
      other: 'Salvar $count atividades',
      name: 'reviewSave',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} atividade salva em {discipline}.} other{{count} atividades salvas em {discipline}.}}`
  String reviewSaved(int count, String discipline) {
    return Intl.plural(
      count,
      one: '$count atividade salva em $discipline.',
      other: '$count atividades salvas em $discipline.',
      name: 'reviewSaved',
      desc: '',
      args: [count, discipline],
    );
  }

  /// `Incluir {title}`
  String reviewInclude(String title) {
    return Intl.message(
      'Incluir $title',
      name: 'reviewInclude',
      desc: '',
      args: [title],
    );
  }

  /// `Corrigir {title}`
  String reviewEdit(String title) {
    return Intl.message(
      'Corrigir $title',
      name: 'reviewEdit',
      desc: '',
      args: [title],
    );
  }

  /// `Corrigir atividade`
  String get reviewEditTitle {
    return Intl.message(
      'Corrigir atividade',
      name: 'reviewEditTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pronto`
  String get reviewEditDone {
    return Intl.message('Pronto', name: 'reviewEditDone', desc: '', args: []);
  }

  /// `Disciplinas`
  String get disciplinesTitle {
    return Intl.message(
      'Disciplinas',
      name: 'disciplinesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Nova disciplina`
  String get disciplinesAdd {
    return Intl.message(
      'Nova disciplina',
      name: 'disciplinesAdd',
      desc: '',
      args: [],
    );
  }

  /// `Importar o plano de ensino (PDF)`
  String get disciplinesAddFromSyllabus {
    return Intl.message(
      'Importar o plano de ensino (PDF)',
      name: 'disciplinesAddFromSyllabus',
      desc: '',
      args: [],
    );
  }

  /// `A disciplina é criada junto com as datas das provas e dos trabalhos.`
  String get disciplinesAddFromSyllabusHint {
    return Intl.message(
      'A disciplina é criada junto com as datas das provas e dos trabalhos.',
      name: 'disciplinesAddFromSyllabusHint',
      desc: '',
      args: [],
    );
  }

  /// `Criar sem plano de ensino`
  String get disciplinesAddManually {
    return Intl.message(
      'Criar sem plano de ensino',
      name: 'disciplinesAddManually',
      desc: '',
      args: [],
    );
  }

  /// `Só o nome e a cor. As atividades você adiciona depois.`
  String get disciplinesAddManuallyHint {
    return Intl.message(
      'Só o nome e a cor. As atividades você adiciona depois.',
      name: 'disciplinesAddManuallyHint',
      desc: '',
      args: [],
    );
  }

  /// `Nenhuma disciplina ainda`
  String get disciplinesEmptyTitle {
    return Intl.message(
      'Nenhuma disciplina ainda',
      name: 'disciplinesEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Crie as disciplinas do semestre aqui, ou adicione um plano de ensino: a disciplina dele é criada junto com as datas.`
  String get disciplinesEmptyMessage {
    return Intl.message(
      'Crie as disciplinas do semestre aqui, ou adicione um plano de ensino: a disciplina dele é criada junto com as datas.',
      name: 'disciplinesEmptyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Opções de {name}`
  String disciplineOptions(String name) {
    return Intl.message(
      'Opções de $name',
      name: 'disciplineOptions',
      desc: '',
      args: [name],
    );
  }

  /// `Editar`
  String get disciplineEdit {
    return Intl.message('Editar', name: 'disciplineEdit', desc: '', args: []);
  }

  /// `Excluir`
  String get disciplineDelete {
    return Intl.message(
      'Excluir',
      name: 'disciplineDelete',
      desc: '',
      args: [],
    );
  }

  /// `Excluir {name}?`
  String disciplineDeleteTitle(String name) {
    return Intl.message(
      'Excluir $name?',
      name: 'disciplineDeleteTitle',
      desc: '',
      args: [name],
    );
  }

  /// `{count, plural, =0{A disciplina vai sair da sua lista. Não dá para desfazer.} one{A disciplina e a atividade dela vão sair da sua lista. Não dá para desfazer.} other{A disciplina e as {count} atividades dela vão sair da sua lista. Não dá para desfazer.}}`
  String disciplineDeleteMessage(int count) {
    return Intl.plural(
      count,
      zero: 'A disciplina vai sair da sua lista. Não dá para desfazer.',
      one: 'A disciplina e a atividade dela vão sair da sua lista. Não dá para desfazer.',
      other:
          'A disciplina e as $count atividades dela vão sair da sua lista. Não dá para desfazer.',
      name: 'disciplineDeleteMessage',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{A foto dela também vai ser excluída.} other{As {count} fotos dela também vão ser excluídas.}}`
  String disciplineDeletePhotos(int count) {
    return Intl.plural(
      count,
      one: 'A foto dela também vai ser excluída.',
      other: 'As $count fotos dela também vão ser excluídas.',
      name: 'disciplineDeletePhotos',
      desc: '',
      args: [count],
    );
  }

  /// `Fotos`
  String get photosTitle {
    return Intl.message('Fotos', name: 'photosTitle', desc: '', args: []);
  }

  /// `{count, plural, =0{Fotos} one{{count} foto} other{{count} fotos}}`
  String photosCount(int count) {
    return Intl.plural(
      count,
      zero: 'Fotos',
      one: '$count foto',
      other: '$count fotos',
      name: 'photosCount',
      desc: '',
      args: [count],
    );
  }

  /// `Fotos de {name}`
  String photosOfDiscipline(String name) {
    return Intl.message(
      'Fotos de $name',
      name: 'photosOfDiscipline',
      desc: '',
      args: [name],
    );
  }

  /// `Tirar foto`
  String get photosTake {
    return Intl.message('Tirar foto', name: 'photosTake', desc: '', args: []);
  }

  /// `Galeria`
  String get photosPick {
    return Intl.message('Galeria', name: 'photosPick', desc: '', args: []);
  }

  /// `Nenhuma foto ainda`
  String get photosEmptyTitle {
    return Intl.message(
      'Nenhuma foto ainda',
      name: 'photosEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Guarde aqui as fotos do quadro e dos materiais desta disciplina. Elas ficam separadas por data.`
  String get photosEmptyMessage {
    return Intl.message(
      'Guarde aqui as fotos do quadro e dos materiais desta disciplina. Elas ficam separadas por data.',
      name: 'photosEmptyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Todas`
  String get photosFilterAll {
    return Intl.message('Todas', name: 'photosFilterAll', desc: '', args: []);
  }

  /// `Um dia`
  String get photosFilterDay {
    return Intl.message('Um dia', name: 'photosFilterDay', desc: '', args: []);
  }

  /// `Mostrar as fotos de um dia`
  String get photosFilterDayHint {
    return Intl.message(
      'Mostrar as fotos de um dia',
      name: 'photosFilterDayHint',
      desc: '',
      args: [],
    );
  }

  /// `Um período`
  String get photosFilterPeriod {
    return Intl.message(
      'Um período',
      name: 'photosFilterPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Mostrar as fotos de um período`
  String get photosFilterPeriodHint {
    return Intl.message(
      'Mostrar as fotos de um período',
      name: 'photosFilterPeriodHint',
      desc: '',
      args: [],
    );
  }

  /// `{first} a {last}`
  String photosPeriod(String first, String last) {
    return Intl.message(
      '$first a $last',
      name: 'photosPeriod',
      desc: '',
      args: [first, last],
    );
  }

  /// `Nenhuma foto neste período.`
  String get photosNoneInPeriod {
    return Intl.message(
      'Nenhuma foto neste período.',
      name: 'photosNoneInPeriod',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{Foto salva.} other{{count} fotos salvas.}}`
  String photosAdded(int count) {
    return Intl.plural(
      count,
      one: 'Foto salva.',
      other: '$count fotos salvas.',
      name: 'photosAdded',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{Uma foto não informa quando foi tirada e ficou com a data de hoje. Abra a foto para mudar.} other{{count} fotos não informam quando foram tiradas e ficaram com a data de hoje. Abra cada uma para mudar.}}`
  String photosAddedUndated(int count) {
    return Intl.plural(
      count,
      one: 'Uma foto não informa quando foi tirada e ficou com a data de hoje. Abra a foto para mudar.',
      other:
          '$count fotos não informam quando foram tiradas e ficaram com a data de hoje. Abra cada uma para mudar.',
      name: 'photosAddedUndated',
      desc: '',
      args: [count],
    );
  }

  /// `Foto {index} de {count}, {day}`
  String photoLabel(int index, int count, String day) {
    return Intl.message(
      'Foto $index de $count, $day',
      name: 'photoLabel',
      desc: '',
      args: [index, count, day],
    );
  }

  /// `Mudar data`
  String get photoChangeDate {
    return Intl.message(
      'Mudar data',
      name: 'photoChangeDate',
      desc: '',
      args: [],
    );
  }

  /// `Data alterada.`
  String get photoDateChanged {
    return Intl.message(
      'Data alterada.',
      name: 'photoDateChanged',
      desc: '',
      args: [],
    );
  }

  /// `Excluir`
  String get photoDelete {
    return Intl.message('Excluir', name: 'photoDelete', desc: '', args: []);
  }

  /// `Excluir esta foto?`
  String get photoDeleteTitle {
    return Intl.message(
      'Excluir esta foto?',
      name: 'photoDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Ela vai sair do app. Não dá para desfazer.`
  String get photoDeleteMessage {
    return Intl.message(
      'Ela vai sair do app. Não dá para desfazer.',
      name: 'photoDeleteMessage',
      desc: '',
      args: [],
    );
  }

  /// `Foto excluída.`
  String get photoDeleted {
    return Intl.message(
      'Foto excluída.',
      name: 'photoDeleted',
      desc: '',
      args: [],
    );
  }

  /// `O arquivo desta foto não está mais no aparelho.`
  String get photoMissing {
    return Intl.message(
      'O arquivo desta foto não está mais no aparelho.',
      name: 'photoMissing',
      desc: '',
      args: [],
    );
  }

  /// `Disciplina excluída.`
  String get disciplineDeleted {
    return Intl.message(
      'Disciplina excluída.',
      name: 'disciplineDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Disciplina criada.`
  String get disciplineCreated {
    return Intl.message(
      'Disciplina criada.',
      name: 'disciplineCreated',
      desc: '',
      args: [],
    );
  }

  /// `Disciplina salva.`
  String get disciplineSaved {
    return Intl.message(
      'Disciplina salva.',
      name: 'disciplineSaved',
      desc: '',
      args: [],
    );
  }

  /// `Você já tem uma disciplina com esse nome.`
  String get disciplineNameInUse {
    return Intl.message(
      'Você já tem uma disciplina com esse nome.',
      name: 'disciplineNameInUse',
      desc: '',
      args: [],
    );
  }

  /// `Editar disciplina`
  String get disciplineSheetEditTitle {
    return Intl.message(
      'Editar disciplina',
      name: 'disciplineSheetEditTitle',
      desc: '',
      args: [],
    );
  }

  /// `Nome`
  String get disciplineName {
    return Intl.message('Nome', name: 'disciplineName', desc: '', args: []);
  }

  /// `Ex.: Cálculo Diferencial e Integral I`
  String get disciplineNameHint {
    return Intl.message(
      'Ex.: Cálculo Diferencial e Integral I',
      name: 'disciplineNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Informe o nome da disciplina.`
  String get disciplineNameRequired {
    return Intl.message(
      'Informe o nome da disciplina.',
      name: 'disciplineNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Cor`
  String get disciplineColor {
    return Intl.message('Cor', name: 'disciplineColor', desc: '', args: []);
  }

  /// `{color, select, green{Verde} blue{Azul} red{Vermelho} purple{Roxo} amber{Âmbar} other{Azul-petróleo}}`
  String disciplineColorName(String color) {
    return Intl.select(
      color,
      {
        'green': 'Verde',
        'blue': 'Azul',
        'red': 'Vermelho',
        'purple': 'Roxo',
        'amber': 'Âmbar',
        'other': 'Azul-petróleo',
      },
      name: 'disciplineColorName',
      desc: '',
      args: [color],
    );
  }

  /// `Criar disciplina`
  String get disciplineCreate {
    return Intl.message(
      'Criar disciplina',
      name: 'disciplineCreate',
      desc: '',
      args: [],
    );
  }

  /// `Salvar`
  String get disciplineSave {
    return Intl.message('Salvar', name: 'disciplineSave', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'pt'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
