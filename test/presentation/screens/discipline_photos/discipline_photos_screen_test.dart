import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/watch_disciplines.dart';
import 'package:semestrefacil/domain/photos/models/photo.dart';
import 'package:semestrefacil/domain/photos/use_cases/add_photos.dart';
import 'package:semestrefacil/domain/photos/use_cases/change_photo_date.dart';
import 'package:semestrefacil/domain/photos/use_cases/delete_photo.dart';
import 'package:semestrefacil/domain/photos/use_cases/recover_photos.dart';
import 'package:semestrefacil/domain/photos/use_cases/watch_photos.dart';
import 'package:semestrefacil/presentation/screens/discipline_photos/discipline_photos_bloc.dart';
import 'package:semestrefacil/presentation/screens/discipline_photos/discipline_photos_screen.dart';
import 'package:semestrefacil/presentation/screens/discipline_photos/photo_viewer_screen.dart';
import 'package:semestrefacil/presentation/widgets/error_view.dart';

import '../../fake_disciplines_repository.dart';
import '../../fake_photos_repository.dart';
import '../../pump_screen.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);

const _third = 'Quarta-feira, 3 de dezembro de 2025';
const _tenth = 'Quarta-feira, 10 de dezembro de 2025';
const _twelfth = 'Sexta-feira, 12 de dezembro de 2025';

/// In a past year, so the labels always show it.
Photo _photo(String id, int day) => Photo(
  id: id,
  disciplineId: 'math',
  path: '/photos/$id.jpg',
  date: DateTime(2025, 12, day),
);

void main() {
  late FakePhotosRepository repository;

  Future<void> pumpPhotos(
    WidgetTester tester, {
    List<Photo>? photos,
    void Function(FakePhotosRepository repository)? prepare,
  }) async {
    repository = FakePhotosRepository(
      photos ?? [_photo('1', 10), _photo('2', 10), _photo('3', 3)],
    );
    prepare?.call(repository);
    final bloc = DisciplinePhotosBloc(
      WatchDisciplines(FakeDisciplinesRepository(const [_math])),
      WatchPhotos(repository),
      AddPhotos(repository),
      RecoverPhotos(repository),
      ChangePhotoDate(repository),
      DeletePhoto(repository),
      disciplineId: 'math',
    )..init();
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const DisciplinePhotosScreen()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder thumbnail(int index, int count, String day) =>
      find.bySemanticsLabel('Foto $index de $count, $day');

  Finder confirmDelete() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Excluir'),
  );

  testWidgets('shows the photos by day, the latest first', (tester) async {
    await pumpPhotos(tester);

    expect(find.text('Fotos de Cálculo II'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(_tenth)).dy,
      lessThan(tester.getTopLeft(find.text(_third)).dy),
    );
    expect(thumbnail(1, 2, _tenth), findsOneWidget);
    expect(thumbnail(2, 2, _tenth), findsOneWidget);
    expect(thumbnail(1, 1, _third), findsOneWidget);
  });

  testWidgets('takes a photo from the empty screen', (tester) async {
    await pumpPhotos(
      tester,
      photos: const [],
      prepare: (repository) => repository.next = [_photo('new', 12)],
    );
    expect(find.text('Nenhuma foto ainda'), findsOneWidget);

    await tapAndSettle(tester, find.text('Tirar foto'));

    expect(repository.lastSource, PhotoSource.camera);
    expect(find.text('Foto salva.'), findsOneWidget);
    expect(thumbnail(1, 1, _twelfth), findsOneWidget);
  });

  testWidgets('tells how many gallery photos had no date', (tester) async {
    await pumpPhotos(
      tester,
      prepare: (repository) => repository
        ..next = [_photo('a', 12), _photo('b', 12)]
        ..undatedCount = 1,
    );

    await tapAndSettle(tester, find.text('Galeria'));

    expect(repository.lastSource, PhotoSource.gallery);
    expect(
      find.textContaining('Uma foto não informa quando foi tirada'),
      findsOneWidget,
    );
  });

  testWidgets('leaving the camera without a photo changes nothing', (
    tester,
  ) async {
    await pumpPhotos(tester);

    await tapAndSettle(tester, find.text('Tirar foto'));

    expect(find.byType(SnackBar), findsNothing);
    expect(repository.photos, hasLength(3));
  });

  testWidgets('saves the photo taken while Android had closed the app', (
    tester,
  ) async {
    await pumpPhotos(
      tester,
      prepare: (repository) => repository
        ..interruptedDisciplineId = 'math'
        ..next = [_photo('new', 12)],
    );

    expect(find.text('Foto salva.'), findsOneWidget);
    expect(thumbnail(1, 1, _twelfth), findsOneWidget);
  });

  testWidgets('filters by one of the days with photos', (tester) async {
    await pumpPhotos(tester);

    await tapAndSettle(tester, find.text('Um dia'));
    await tapAndSettle(tester, find.text('3'));
    // A day without photos can't be chosen.
    await tapAndSettle(tester, find.text('5'));
    await tapAndSettle(tester, find.text('OK'));

    expect(find.text('3 de dez.'), findsOneWidget);
    expect(find.text(_third), findsOneWidget);
    expect(find.text(_tenth), findsNothing);

    await tapAndSettle(tester, find.text('Todas'));
    expect(find.text(_tenth), findsOneWidget);
  });

  testWidgets('filters by a period', (tester) async {
    await pumpPhotos(tester);

    await tapAndSettle(tester, find.text('Um período'));
    await tapAndSettle(tester, find.text('4'));
    await tapAndSettle(tester, find.text('10'));
    await tapAndSettle(tester, find.text('Salvar'));

    expect(find.text('4 de dez. a 10 de dez.'), findsOneWidget);
    expect(find.text(_tenth), findsOneWidget);
    expect(find.text(_third), findsNothing);
  });

  testWidgets('a new photo shows even when the filter left it out', (
    tester,
  ) async {
    await pumpPhotos(
      tester,
      prepare: (repository) => repository.next = [_photo('new', 12)],
    );
    await tapAndSettle(tester, find.text('Um dia'));
    await tapAndSettle(tester, find.text('OK'));
    expect(find.text(_third), findsNothing);

    await tapAndSettle(tester, find.text('Tirar foto'));

    expect(thumbnail(1, 1, _twelfth), findsOneWidget);
    expect(thumbnail(1, 2, _tenth), findsOneWidget);
  });

  testWidgets('opens a photo and goes on to the others', (tester) async {
    await pumpPhotos(tester);

    await tapAndSettle(tester, thumbnail(2, 2, _tenth));
    expect(find.byType(PhotoViewerScreen), findsOneWidget);
    expect(find.text(_tenth), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(_third), findsOneWidget);
  });

  testWidgets('two fingers zoom in, sideways too, without changing the photo', (
    tester,
  ) async {
    // As on Android, where a drag starts sooner than in tests: after 8 dp.
    tester.view.gestureSettings = GestureSettings(
      physicalTouchSlop: 8 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetGestureSettings);
    await pumpPhotos(tester);
    await tapAndSettle(tester, thumbnail(1, 1, _third));
    double scale() => tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!
        .value
        .getMaxScaleOnAxis();

    // The fingers open along the same line the pages move.
    final center = tester.getCenter(find.byType(PageView));
    final left = await tester.startGesture(center - const Offset(40, 0));
    final right = await tester.startGesture(center + const Offset(40, 0));
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      await left.moveBy(const Offset(-10, 0));
      await right.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await tester.pumpAndSettle();

    expect(scale(), greaterThan(1.5));
    expect(find.text(_third), findsOneWidget);
  });

  testWidgets('changes the date and stays on the photo', (tester) async {
    await pumpPhotos(tester);
    await tapAndSettle(tester, thumbnail(1, 1, _third));

    await tapAndSettle(tester, find.text('Mudar data'));
    await tapAndSettle(tester, find.text('12'));
    await tapAndSettle(tester, find.text('OK'));

    expect(
      repository.photos.firstWhere((photo) => photo.id == '3').date,
      DateTime(2025, 12, 12),
    );
    expect(find.text(_twelfth), findsOneWidget);
    expect(find.text('Data alterada.'), findsOneWidget);
  });

  testWidgets('deletes after confirming, and closes on the last one', (
    tester,
  ) async {
    await pumpPhotos(tester, photos: [_photo('1', 10), _photo('2', 3)]);
    await tapAndSettle(tester, thumbnail(1, 1, _tenth));

    await tapAndSettle(tester, find.text('Excluir'));
    await tapAndSettle(tester, find.text('Cancelar'));
    expect(repository.photos, hasLength(2));

    await tapAndSettle(tester, find.text('Excluir'));
    await tapAndSettle(tester, confirmDelete());
    // On to the next one.
    expect(repository.photos.single.id, '2');
    expect(find.text(_third), findsOneWidget);

    // The first message covers the buttons while it shows.
    await tester.pumpAndSettle(const Duration(seconds: 4));
    await tapAndSettle(tester, find.text('Excluir'));
    await tapAndSettle(tester, confirmDelete());
    expect(find.byType(PhotoViewerScreen), findsNothing);
    expect(find.text('Nenhuma foto ainda'), findsOneWidget);
  });

  testWidgets('tells when a photo is not saved', (tester) async {
    await pumpPhotos(tester);
    repository.fails = true;

    await tapAndSettle(tester, find.text('Tirar foto'));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('offers to try again when the photos do not load', (
    tester,
  ) async {
    await pumpPhotos(tester, prepare: (repository) => repository.fails = true);
    expect(find.byType(ErrorView), findsOneWidget);

    repository.fails = false;
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(ErrorView),
        matching: find.byType(ElevatedButton),
      ),
    );

    expect(find.text(_tenth), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpPhotos(tester, photos: [_photo('1', 10)]);
    expect(tester.takeException(), isNull);

    final photo = find.byKey(const ValueKey('1'));
    await tester.scrollUntilVisible(photo, 100);
    await tester.ensureVisible(photo);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, photo);
    expect(find.byType(PhotoViewerScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
