import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/app.dart';
import 'package:semestrefacil/data/database/app_database.dart';
import 'package:semestrefacil/data/photos/datasource/image_picker_datasource.dart';
import 'package:semestrefacil/data/photos/datasource/photo_files_datasource.dart';
import 'package:semestrefacil/data/reminders/datasource/notifications_datasource.dart';
import 'package:semestrefacil/data/syllabus/datasource/file_picker_datasource.dart';
import 'package:semestrefacil/data/syllabus/datasource/pdf_text_datasource.dart';
import 'package:semestrefacil/di/di_setup.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/repository/activities_repository.dart';
import 'package:semestrefacil/domain/disciplines/repository/disciplines_repository.dart';
import 'package:semestrefacil/presentation/navigation/navigation_controller.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_screen.dart';
import 'package:semestrefacil/presentation/screens/calendar/calendar_screen.dart';
import 'package:semestrefacil/presentation/screens/discipline_photos/discipline_photos_screen.dart';
import 'package:semestrefacil/presentation/screens/disciplines/disciplines_screen.dart';
import 'package:semestrefacil/presentation/screens/syllabus_review/syllabus_review_screen.dart';
import 'package:semestrefacil/presentation/screens/syllabus_upload/syllabus_upload_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notifications_datasource.dart';
import 'presentation/pump_screen.dart';

class _FakeFilePicker implements FilePickerDataSource {
  @override
  Future<PickedFile?> pickPdf() async =>
      (name: 'calculo.pdf', path: '/cache/calculo.pdf', sizeInBytes: 2048);
}

class _FakePdfText implements PdfTextDataSource {
  final List<String> lines;

  _FakePdfText(this.lines);

  @override
  Stream<PdfPageLines> readPages(String path) async* {
    yield (pageNumber: 1, pageCount: 1, lines: lines);
  }
}

class _FakeImagePicker implements ImagePickerDataSource {
  @override
  Future<String?> takePhoto() async => '/cache/board.jpg';

  @override
  Future<List<String>> pickPhotos() async => const [];

  @override
  Future<List<String>> retrieveLostPhotos() async => const ['/cache/lost.jpg'];
}

/// Widget tests can't wait for real files.
class _FakePhotoFiles implements PhotoFilesDataSource {
  final fileNames = <String>{};

  @override
  Future<String> getFolder() async => '/photos';

  @override
  Future<void> save(String path, String fileName) async =>
      fileNames.add(fileName);

  @override
  Future<void> delete(Iterable<String> fileNames) async =>
      this.fileNames.removeAll(fileNames);

  @override
  Future<DateTime?> readDate(String path) async => null;
}

void main() {
  late FakeNotificationsDataSource notifications;
  late _FakePhotoFiles photoFiles;

  Future<void> pumpApp(
    WidgetTester tester, {
    required Locale locale,
    // Already decided, so the offer doesn't push the list down.
    Map<String, Object> savedPrefs = const {'reminders_status': 'off'},
    Future<void> Function()? prepare,
  }) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    SharedPreferences.setMockInitialValues(savedPrefs);
    await configureDependencies();
    addTearDown(getIt.reset);
    await getIt.unregister<AppDatabase>();
    getIt.registerSingleton<AppDatabase>(
      AppDatabase(
        // Otherwise a timer outlives each closed stream and fails the test.
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      ),
      dispose: (database) => database.close(),
    );
    notifications = FakeNotificationsDataSource();
    await getIt.unregister<NotificationsDataSource>();
    getIt.registerSingleton<NotificationsDataSource>(notifications);
    photoFiles = _FakePhotoFiles();
    await getIt.unregister<PhotoFilesDataSource>();
    getIt.registerSingleton<PhotoFilesDataSource>(photoFiles);
    await getIt.unregister<ImagePickerDataSource>();
    getIt.registerSingleton<ImagePickerDataSource>(_FakeImagePicker());
    await prepare?.call();

    await tester.pumpWidget(
      SemestreFacilApp(navigationController: NavigationController()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(NavigationDestination, label));
    await tester.pumpAndSettle();
  }

  /// Saves a discipline with one exam, as the student would.
  Future<void> seed({required String title, required DateTime date}) async {
    final discipline = await getIt<DisciplinesRepository>().addDiscipline(
      name: 'Banco de Dados',
      colorIndex: 0,
    );
    await getIt<ActivitiesRepository>().addActivity(
      discipline: discipline,
      type: ActivityType.exam,
      title: title,
      date: date,
    );
  }

  testWidgets('opens on the activities in Portuguese, with a welcome', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));

    expect(find.byType(ActivitiesScreen), findsOneWidget);
    expect(find.text('Seu semestre em um só lugar'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('the bottom bar switches tabs, each kept as it was', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Prova 1: modelo relacional e SQL', date: DateTime.now());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trabalhos e outros'));
    await tester.pumpAndSettle();
    expect(find.text('Nada além de provas por enquanto.'), findsOneWidget);

    await openTab(tester, 'Calendário');
    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.byType(ActivitiesScreen), findsNothing);

    await openTab(tester, 'Disciplinas');
    expect(find.byType(DisciplinesScreen), findsOneWidget);
    expect(find.text('Banco de Dados'), findsOneWidget);

    await openTab(tester, 'Atividades');
    expect(find.text('Nada além de provas por enquanto.'), findsOneWidget);
  });

  testWidgets('the bottom bar fits a small screen with large text', (
    tester,
  ) async {
    useSmallScreenWithLargeText(tester);
    await pumpApp(tester, locale: const Locale('pt', 'BR'));

    await openTab(tester, 'Disciplinas');

    expect(find.byType(DisciplinesScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the bottom bar keeps clear of the system bar, not the status bar',
    (tester) async {
      // A phone's status bar and gesture bar, in physical pixels.
      tester.view.padding = const FakeViewPadding(top: 156, bottom: 72);
      addTearDown(tester.view.reset);
      await pumpApp(tester, locale: const Locale('pt', 'BR'));

      final bottomInset = 72 / tester.view.devicePixelRatio;
      final bar = tester.getRect(find.byType(NavigationBar));
      expect(bar.height, 80 + bottomInset);
      expect(
        bar.bottom,
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
      );
    },
  );

  testWidgets('back from another tab returns to the activities', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await openTab(tester, 'Disciplinas');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ActivitiesScreen), findsOneWidget);
    expect(find.byType(DisciplinesScreen), findsNothing);
  });

  testWidgets('follows an English device', (tester) async {
    await pumpApp(tester, locale: const Locale('en', 'US'));

    expect(find.text('Your semester in one place'), findsOneWidget);
  });

  testWidgets('falls back to Portuguese on unsupported languages', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('fr', 'FR'));

    expect(find.text('Seu semestre em um só lugar'), findsOneWidget);
  });

  testWidgets('restores the saved theme', (tester) async {
    await pumpApp(
      tester,
      locale: const Locale('pt', 'BR'),
      savedPrefs: {'app_theme_mode': 'dark'},
    );

    final context = tester.element(find.byType(ActivitiesScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('saves the dates of a syllabus and shows them with the rest', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    final year = DateTime.now().year + 1;
    await getIt.unregister<FilePickerDataSource>();
    getIt.registerFactory<FilePickerDataSource>(_FakeFilePicker.new);
    await getIt.unregister<PdfTextDataSource>();
    getIt.registerFactory<PdfTextDataSource>(
      () => _FakePdfText([
        'Disciplina: Cálculo Numérico',
        'Cronograma:',
        '1   15/10/$year   Prova 1',
        '2   20/10/$year   Correção da Prova 1',
        '3   22/10/$year   Lista 3',
      ]),
    );

    await tester.tap(find.text('Adicionar plano de ensino'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusUploadScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Escolher PDF'));
    await tester.pumpAndSettle();
    expect(find.text('2 datas encontradas'), findsOneWidget);

    await tester.tap(find.text('Revisar e salvar'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusReviewScreen), findsOneWidget);

    await tester.tap(find.text('Salvar 2 atividades'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusUploadScreen), findsOneWidget);
    expect(find.text('2 atividades salvas'), findsNWidgets(2));

    await tester.tap(find.text('Ver atividades'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivitiesScreen), findsOneWidget);
    expect(find.byType(SyllabusUploadScreen), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Lista 3'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // In the list, and on the board as the next one up.
    expect(find.text('Prova 1'), findsNWidgets(2));
    expect(find.text('Cálculo Numérico'), findsOneWidget);
    expect(find.text('Correção da Prova 1'), findsNothing);
    // Back on the tab, not over another copy of it.
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('adding a syllabus from the disciplines returns to them', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Prova 1: modelo relacional e SQL', date: DateTime.now());
    await openTab(tester, 'Disciplinas');

    await tester.tap(
      find.widgetWithText(FloatingActionButton, 'Nova disciplina'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importar o plano de ensino (PDF)'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusUploadScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(DisciplinesScreen), findsOneWidget);
  });

  testWidgets('adds, edits and deletes an activity', (tester) async {
    Future<void> openMenu(String title) async {
      final menu = find.byTooltip('Opções de $title');
      await tester.scrollUntilVisible(menu, 200);
      await tester.ensureVisible(menu);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
    }

    await pumpApp(tester, locale: const Locale('pt', 'BR'));

    // Add, due today so it lands on an already visible section.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Resumo do capítulo 4');
    await tester.tap(find.widgetWithText(TextButton, 'Nova disciplina'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Banco de Dados',
    );
    await tester.tap(find.text('Criar disciplina'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Escolha a data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolha a data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivitiesScreen), findsOneWidget);
    expect(find.text('Atividade salva.'), findsOneWidget);

    // Edit
    await openMenu('Resumo do capítulo 4');
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Resumo do capítulo 5');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Resumo do capítulo 4'), findsNothing);

    // Delete
    await openMenu('Resumo do capítulo 5');
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Resumo do capítulo 5'), findsNothing);
  });

  testWidgets('an activity edited from the calendar shows the change', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Prova 1: modelo relacional e SQL', date: DateTime.now());
    await openTab(tester, 'Calendário');
    expect(find.byType(CalendarScreen), findsOneWidget);

    final today = DateTime.now();
    final todayCell = find.byKey(
      ValueKey(DateTime(today.year, today.month, today.day)),
    );
    await tester.tap(todayCell);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Prova 1: modelo relacional e SQL'),
      200,
    );
    await tester.tap(find.text('Prova 1: modelo relacional e SQL'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Prova remarcada');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text('Prova remarcada'), findsOneWidget);
    expect(find.text('Prova 1: modelo relacional e SQL'), findsNothing);
  });

  testWidgets('tapping an activity opens it for editing', (tester) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Lista 2: álgebra relacional', date: DateTime.now());
    await tester.pumpAndSettle();

    // The last one: the first is on the board, as the next one up.
    await tester.tap(find.text('Lista 2: álgebra relacional').last);
    await tester.pumpAndSettle();

    expect(find.text('Editar atividade'), findsOneWidget);
    expect(find.text('Lista 2: álgebra relacional'), findsOneWidget);
  });

  testWidgets('reminds of the activities until they are deleted', (
    tester,
  ) async {
    await pumpApp(
      tester,
      locale: const Locale('pt', 'BR'),
      savedPrefs: const {},
    );
    await seed(
      title: 'Prova 1',
      date: DateTime.now().add(const Duration(days: 30)),
    );
    await tester.pumpAndSettle();
    expect(notifications.scheduled, isEmpty);

    await tester.ensureVisible(find.text('Ativar lembretes'));
    await tester.tap(find.text('Ativar lembretes'));
    await tester.pumpAndSettle();
    expect(notifications.scheduled.map((one) => one.title), [
      'Em 7 dias: Prova 1',
      'Amanhã: Prova 1',
    ]);
    expect(notifications.scheduled.first.body, 'Prova · Banco de Dados');

    await tester.tap(find.byTooltip('Lembretes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uma semana antes'));
    await tester.pumpAndSettle();
    expect(notifications.scheduled.single.title, 'Amanhã: Prova 1');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openTab(tester, 'Disciplinas');
    await tester.tap(find.byTooltip('Opções de Banco de Dados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(notifications.scheduled, isEmpty);
  });

  testWidgets('keeps photos in a discipline until it is deleted', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Prova 1', date: DateTime.now());
    await openTab(tester, 'Disciplinas');

    await tester.tap(find.text('Fotos'));
    await tester.pumpAndSettle();
    expect(find.text('Fotos de Banco de Dados'), findsOneWidget);
    await tester.tap(find.text('Tirar foto'));
    await tester.pumpAndSettle();
    expect(photoFiles.fileNames, hasLength(1));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1 foto'), findsOneWidget);

    await tester.tap(find.byTooltip('Opções de Banco de Dados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(photoFiles.fileNames, isEmpty);
  });

  testWidgets('returns to the photos when Android closed the app meanwhile', (
    tester,
  ) async {
    await pumpApp(
      tester,
      locale: const Locale('pt', 'BR'),
      savedPrefs: const {
        'reminders_status': 'off',
        'photos_interrupted_discipline_id': '1',
      },
      prepare: () => seed(title: 'Prova 1', date: DateTime.now()),
    );

    expect(find.byType(DisciplinePhotosScreen), findsOneWidget);
    expect(photoFiles.fileNames, hasLength(1));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ActivitiesScreen), findsOneWidget);
  });

  testWidgets('a deleted discipline takes its activities along', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await seed(title: 'Prova 1: modelo relacional e SQL', date: DateTime.now());

    await openTab(tester, 'Disciplinas');
    expect(find.byType(DisciplinesScreen), findsOneWidget);
    expect(find.text('1 atividade'), findsOneWidget);

    await tester.tap(find.byTooltip('Opções de Banco de Dados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma disciplina ainda'), findsOneWidget);

    await openTab(tester, 'Atividades');
    expect(find.text('Seu semestre em um só lugar'), findsOneWidget);
  });
}
