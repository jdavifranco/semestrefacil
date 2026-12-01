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
  String get homeTitle {
    return Intl.message(
      'Seu semestre em um só lugar',
      name: 'homeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.`
  String get homeMessage {
    return Intl.message(
      'Adicione os planos de ensino e acompanhe as provas e os trabalhos de cada disciplina.',
      name: 'homeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Adicionar plano de ensino`
  String get homeAddSyllabus {
    return Intl.message(
      'Adicionar plano de ensino',
      name: 'homeAddSyllabus',
      desc: '',
      args: [],
    );
  }

  /// `Ver atividades`
  String get homeSeeActivities {
    return Intl.message(
      'Ver atividades',
      name: 'homeSeeActivities',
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

  /// `Trabalhos e listas`
  String get activitiesFilterTasks {
    return Intl.message(
      'Trabalhos e listas',
      name: 'activitiesFilterTasks',
      desc: '',
      args: [],
    );
  }

  /// `Nenhuma atividade ainda`
  String get activitiesEmptyTitle {
    return Intl.message(
      'Nenhuma atividade ainda',
      name: 'activitiesEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Adicione o plano de ensino de uma disciplina para ver as provas e os trabalhos dela aqui.`
  String get activitiesEmptyMessage {
    return Intl.message(
      'Adicione o plano de ensino de uma disciplina para ver as provas e os trabalhos dela aqui.',
      name: 'activitiesEmptyMessage',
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

  /// `Nenhum trabalho ou lista por enquanto.`
  String get activitiesNoTasks {
    return Intl.message(
      'Nenhum trabalho ou lista por enquanto.',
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
