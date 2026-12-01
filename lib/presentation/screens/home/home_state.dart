class HomeState {
  final bool isLoading;
  final bool hasError;
  final String? error;

  const HomeState({this.isLoading = true, this.hasError = false, this.error});

  HomeState copyWith({
    bool? isLoading,
    bool? hasError,
    String? error,
    bool clearError = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
