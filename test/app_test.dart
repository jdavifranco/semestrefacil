import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/app.dart';
import 'package:semestrefacil/di/di_setup.dart';
import 'package:semestrefacil/presentation/navigation/navigation_controller.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_screen.dart';
import 'package:semestrefacil/presentation/screens/home/home_screen.dart';
import 'package:semestrefacil/presentation/screens/syllabus_upload/syllabus_upload_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester tester, {
    required Locale locale,
    Map<String, Object> savedPrefs = const {},
  }) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    SharedPreferences.setMockInitialValues(savedPrefs);
    await configureDependencies();
    addTearDown(getIt.reset);

    await tester.pumpWidget(
      SemestreFacilApp(navigationController: NavigationController()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on home in Portuguese', (tester) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('SemestreFácil'), findsOneWidget);
    expect(find.text('Seu semestre em um só lugar'), findsOneWidget);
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

    final context = tester.element(find.byType(HomeScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('goes from the syllabus upload to the activities and back home', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));

    await tester.tap(find.text('Adicionar plano de ensino'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusUploadScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Escolher PDF'));
    // The mocked picker and reading take a few seconds.
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.tap(find.text('Ver atividades'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivitiesScreen), findsOneWidget);
    expect(find.byType(SyllabusUploadScreen), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ActivitiesScreen), findsNothing);
  });

  testWidgets('adding a syllabus from the activities returns to them', (
    tester,
  ) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await tester.tap(find.text('Ver atividades'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar plano de ensino'));
    await tester.pumpAndSettle();
    expect(find.byType(SyllabusUploadScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ActivitiesScreen), findsOneWidget);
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
    await tester.tap(find.text('Ver atividades'));
    await tester.pumpAndSettle();

    // Add, due today so it lands on an already visible section.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Resumo do capítulo 4');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banco de Dados').last);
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

  testWidgets('tapping an activity opens it for editing', (tester) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    await tester.tap(find.text('Ver atividades'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lista 2: álgebra relacional'));
    await tester.pumpAndSettle();

    expect(find.text('Editar atividade'), findsOneWidget);
    expect(find.text('Lista 2: álgebra relacional'), findsOneWidget);
  });
}
