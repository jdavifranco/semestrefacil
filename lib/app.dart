import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'di/di_setup.dart';
import 'generated/l10n.dart';
import 'presentation/blocs/main_bloc/main_bloc.dart';
import 'presentation/navigation/navigation_controller.dart';
import 'presentation/theme/app_theme.dart';

class SemestreFacilApp extends StatelessWidget {
  final NavigationController navigationController;

  const SemestreFacilApp({super.key, required this.navigationController});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MainBloc>(
      create: (_) => MainBloc(getIt(), getIt()),
      child: BlocBuilder<MainBloc, MainState>(
        builder: (context, state) {
          return MaterialApp.router(
            routerConfig: navigationController.router,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => S.of(context).appTitle,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            localeResolutionCallback: (locale, supportedLocales) {
              for (final supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale?.languageCode) {
                  return supportedLocale;
                }
              }
              // Default to Portuguese if the device language is not supported
              return const Locale('pt');
            },
          );
        },
      ),
    );
  }
}
