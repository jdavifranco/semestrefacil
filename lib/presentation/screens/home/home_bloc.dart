import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import 'home_effect.dart';
import 'home_state.dart';

class HomeBloc extends Cubit<HomeState> {
  final _effectStreamController = BehaviorSubject<HomeEffect>();
  Stream<HomeEffect> get effectStream => _effectStreamController.stream;

  HomeBloc() : super(const HomeState());

  Future<void> init() async {
    emit(state.copyWith(isLoading: true, hasError: false, clearError: true));
    // Load the home data through use cases here once they exist.
    emit(state.copyWith(isLoading: false));
  }

  @override
  Future<void> close() {
    _effectStreamController.close();
    return super.close();
  }
}
