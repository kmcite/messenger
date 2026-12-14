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

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.peer});

  final Applicant peer;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final me = context.read<AuthBloc>().state.currentApplicant;
      if (me == null) return;
      context.read<MessagesBloc>().add(
            DirectThreadOpened(widget.peer.id, me.id),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final peer = widget.peer;
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        final me = auth.currentApplicant;
        if (me == null) {
          return const Scaffold(
            body: Center(child: Text('Sign in to chat')),
          );
        }
        final peerLabel =
            peer.name.isNotEmpty ? peer.name : peer.email;
        final initials = applicantInitials(peer.name, peer.email);

        return BlocBuilder<MessagesBloc, MessagesState>(
          builder: (context, messages) {
            final thread = messages.threadWith(me.id, peer.id);
            return Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      child: Text(
                        initials,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(peerLabel),
                          Text(
                            peer.email,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              body: Column(
                children: [
                  Expanded(
                    child: thread.isEmpty
                        ? EmptyState(
                            icon: Icons.forum_outlined,
                            title: 'Start chatting with $peerLabel',
                            subtitle:
                                'Messages are stored on this device and shared via your database.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            itemCount: thread.length,
                            itemBuilder: (context, index) {
                              final message = thread[index];
                              final isMine = message.senderId == me.id;
                              return ChatBubble(
                                message: message,
                                isMine: isMine,
                                senderLabel: isMine
                                    ? null
                                    : peerLabel,
                                onDelete: isMine
                                    ? () {
                                        final contacts = context
                                            .read<ApplicantsBloc>()
                                            .state
                                            .applicants;
                                        context.read<MessagesBloc>().add(
                                              MessageRemoved(
                                                message,
                                                contacts,
                                                me.id,
                                              ),
                                            );
                                      }
                                    : null,
                              );
                            },
                          ),
                  ),
                  const Divider(height: 1),
                  ChatComposer(
                    onSend: (text) {
                      context.read<MessagesBloc>().add(
                            ThreadMessageSubmitted(
                              recipientId: peer.id,
                              text: text,
                              senderId: me.id,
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
  }
}