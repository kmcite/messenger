import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';
import 'package:messenger/features/messages/chat_bubble.dart';
import 'package:messenger/features/messages/chat_composer.dart';
import 'package:messenger/features/shared/empty_state.dart';
import 'package:messenger/features/shared/format_time.dart';
import 'package:messenger/main.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/models/message.dart';

class GlobalMessages extends StatefulWidget {
  const GlobalMessages({super.key});

  @override
  State<GlobalMessages> createState() => _GlobalMessagesState();
}

class _GlobalMessagesState extends State<GlobalMessages> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markViewed());
  }

  void _markViewed() {
    final userId = context.read<AuthBloc>().state.currentApplicant?.id;
    if (userId == null) return;
    context.read<MessagesBloc>().add(GlobalBroadcastOpened(userId));
  }

  String _senderLabel(Message message, List<Applicant> contacts, int? meId) {
    if (meId != null && message.senderId == meId) return 'You';
    final senderId = message.senderId;
    if (senderId == null) return 'Unknown';
    for (final contact in contacts) {
      if (contact.id == senderId) {
        return applicantDisplayName(contact.name, contact.email);
      }
    }
    return 'User $senderId';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        final me = auth.currentApplicant;
        if (me == null) {
          return const Scaffold(
            body: Center(child: Text('Sign in to view broadcasts')),
          );
        }
        return BlocBuilder<ApplicantsBloc, ApplicantsState>(
          builder: (context, applicantsState) {
            return BlocBuilder<MessagesBloc, MessagesState>(
              builder: (context, state) {
                final contacts = applicantsState.applicants;
                final messages = state.globalMessages;
                return Scaffold(
                  appBar: AppBar(
                    title: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Broadcast'),
                        Text(
                          'Visible to everyone',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  body: Column(
                    children: [
                      Expanded(
                        child: messages.isEmpty
                            ? const EmptyState(
                                icon: Icons.campaign_outlined,
                                title: 'No broadcasts yet',
                                subtitle:
                                    'Send a message everyone can see.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final message = messages[index];
                                  final isMine = message.senderId == me.id;
                                  final label = _senderLabel(
                                    message,
                                    contacts,
                                    me.id,
                                  );
                                  return ChatBubble(
                                    message: message,
                                    isMine: isMine,
                                    senderLabel: label,
                                    onDelete: isMine
                                        ? () => context
                                            .read<MessagesBloc>()
                                            .add(GlobalMessageRemoved(message))
                                        : null,
                                  );
                                },
                              ),
                      ),
                      const Divider(height: 1),
                      ChatComposer(
                        onSend: (text) {
                          context.read<MessagesBloc>().add(
                                GlobalMessageDraftSubmitted(
                                  senderId: me.id,
                                  text: text,
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}