import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';
import 'package:messenger/business/settings_bloc.dart';
import 'package:messenger/features/auth/auth_view.dart';
import 'package:messenger/features/messages/home.dart';
import 'package:messenger/features/messages/messages_data_sync.dart';
import 'package:messenger/navigation/navigation.dart';
import 'package:messenger/repositories/applicants_repository.dart';
import 'package:messenger/repositories/messages_repository.dart';
import 'package:messenger/repositories/settings_repository.dart';
import 'package:messenger/utils/storage.dart';

export 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initMessengerStorage();
  final savedDark = await SettingsRepository().loadDarkMode();
  runApp(MessengerApplication(initialDarkMode: savedDark));
}

class MessengerApplication extends StatelessWidget {
  const MessengerApplication({super.key, this.initialDarkMode = false});

  final bool initialDarkMode;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ApplicantsRepository()),
        RepositoryProvider(create: (_) => MessagesRepository()),
        RepositoryProvider(create: (_) => SettingsRepository()),
      ],
      child: Builder(
        builder: (context) {
          final applicantsRepository = context.read<ApplicantsRepository>();
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    ApplicantsBloc(applicantsRepository)
                      ..add(const ApplicantsStarted()),
              ),
              BlocProvider(
                create: (context) => AuthBloc(
                  applicantsRepository,
                  context.read<ApplicantsBloc>(),
                ),
              ),
              BlocProvider(
                create: (context) =>
                    MessagesBloc(context.read<MessagesRepository>())
                      ..add(const MessagesStarted([], null)),
              ),
              BlocProvider(
                create: (context) => SettingsBloc(
                  settingsRepository: context.read<SettingsRepository>(),
                  applicantsRepository: applicantsRepository,
                  authBloc: context.read<AuthBloc>(),
                  applicantsBloc: context.read<ApplicantsBloc>(),
                )..add(SettingsStarted(initialDarkMode)),
              ),
            ],
            child: const MessagesDataSync(child: _MessengerAppShell()),
          );
        },
      ),
    );
  }
}

class _MessengerAppShell extends StatelessWidget {
  const _MessengerAppShell();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.authenticated != current.authenticated,
      listener: (context, state) {
        final navigator = navigation.key.currentState;
        if (navigator == null) return;
        if (state.authenticated) {
          navigation.pushAndRemoveUntil(const MessagesPage());
        } else {
          navigation.pushAndRemoveUntil(const AuthenticationView());
        }
      },
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settings) {
          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, auth) {
              return MaterialApp(
                navigatorKey: navigation.key,
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  useMaterial3: true,
                  colorSchemeSeed: Colors.indigo,
                  brightness: Brightness.light,
                  inputDecorationTheme: const InputDecorationTheme(
                    border: OutlineInputBorder(),
                  ),
                ),
                darkTheme: ThemeData(
                  useMaterial3: true,
                  colorSchemeSeed: Colors.indigo,
                  brightness: Brightness.dark,
                  inputDecorationTheme: const InputDecorationTheme(
                    border: OutlineInputBorder(),
                  ),
                ),
                themeMode:
                    settings.darkMode ? ThemeMode.dark : ThemeMode.light,
                home: auth.authenticated
                    ? const MessagesPage()
                    : const AuthenticationView(),
              );
            },
          );
        },
      ),
    );
  }
}