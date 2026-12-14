import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';

/// Keeps [MessagesBloc] conversation indexes in sync with auth + contacts.
class MessagesDataSync extends StatefulWidget {
  const MessagesDataSync({super.key, required this.child});

  final Widget child;

  @override
  State<MessagesDataSync> createState() => _MessagesDataSyncState();
}

class _MessagesDataSyncState extends State<MessagesDataSync> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  void _sync() {
    if (!mounted) return;
    final applicants = context.read<ApplicantsBloc>().state.applicants;
    final userId = context.read<AuthBloc>().state.currentApplicant?.id;
    context.read<MessagesBloc>().add(
          MessagesContactsUpdated(applicants, userId),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ApplicantsBloc, ApplicantsState>(
          listenWhen: (previous, current) =>
              previous.applicants != current.applicants,
          listener: (_, __) => _sync(),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.currentApplicant?.id != current.currentApplicant?.id,
          listener: (_, __) => _sync(),
        ),
      ],
      child: widget.child,
    );
  }
}