import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';
import 'package:semestrefacil/presentation/screens/home/home_bloc.dart';
import 'package:semestrefacil/presentation/screens/home/home_effect.dart';
import 'package:semestrefacil/presentation/screens/home/home_screen.dart';
import 'package:semestrefacil/presentation/screens/home/home_state.dart';

import '../../pump_screen.dart';

class _FakeHomeBloc extends Cubit<HomeState> implements HomeBloc {
  final effects = BehaviorSubject<HomeEffect>();
  int initCalls = 0;

  _FakeHomeBloc(super.initialState);

  @override
  Stream<HomeEffect> get effectStream => effects.stream;

  @override
  Future<void> init() async => initCalls++;
}

void main() {
  Future<_FakeHomeBloc> pumpHome(WidgetTester tester, HomeState state) async {
    final bloc = _FakeHomeBloc(state);
    addTearDown(bloc.close);

    await pumpScreen(
      tester,
      BlocProvider<HomeBloc>.value(value: bloc, child: const HomeScreen()),
    );
    return bloc;
  }

  testWidgets('shows a spinner while loading', (tester) async {
    await pumpHome(tester, const HomeState(isLoading: true));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('retries from the error view', (tester) async {
    final bloc = await pumpHome(
      tester,
      const HomeState(isLoading: false, hasError: true),
    );

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));

    expect(bloc.initCalls, 1);
  });

  testWidgets('shows error effects in a snackbar', (tester) async {
    final bloc = await pumpHome(tester, const HomeState(isLoading: false));

    bloc.effects.add(HomeErrorEffect(message: 'Falha ao carregar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Falha ao carregar'), findsOneWidget);
  });
}
