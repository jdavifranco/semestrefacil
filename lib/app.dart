import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'di/di_setup.dart';
import 'domain/photos/use_cases/recover_photos.dart';
import 'generated/l10n.dart';
import 'presentation/blocs/main_bloc/main_bloc.dart';
import 'presentation/blocs/reminders_bloc/reminders_bloc.dart';
import 'presentation/navigation/navigation_controller.dart';
import 'presentation/screens/discipline_photos/discipline_photos_entry.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/widgets/reminders_keeper.dart';

class SemestreFacilApp extends StatefulWidget {
  final NavigationController navigationController;

  const SemestreFacilApp({super.key, required this.navigationController});

  @override
  State<SemestreFacilApp> createState() => _SemestreFacilAppState();
}

class _SemestreFacilAppState extends State<SemestreFacilApp> {
  @override
  void initState() {
    super.initState();
    _returnToPhotos();
  }

  /// Back to where the student was when Android closed the app to free memory
  /// for the camera. That screen then saves the photo they took.
  void _returnToPhotos() {
    final disciplineId = getIt<RecoverPhotos>().disciplineId;
    if (disciplineId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.navigationController.router.push(
        DisciplinePhotosEntry.location(disciplineId),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MainBloc>(create: (_) => MainBloc(getIt(), getIt())),
        BlocProvider<RemindersBloc>(
          create: (_) =>
              RemindersBloc(getIt(), getIt(), getIt(), getIt(), getIt()),
        ),
      ],
      child: BlocBuilder<MainBloc, MainState>(
        builder: (context, state) {
          return MaterialApp.router(
            routerConfig: widget.navigationController.router,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => S.of(context).appTitle,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            builder: (_, child) =>
                RemindersKeeper(child: child ?? const SizedBox.shrink()),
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
