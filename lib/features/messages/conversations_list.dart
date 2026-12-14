import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';
import 'package:messenger/features/messages/chat_page.dart';
import 'package:messenger/features/shared/empty_state.dart';
import 'package:messenger/features/shared/format_time.dart';
import 'package:messenger/main.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/navigation/navigation.dart';

class ConversationsList extends StatelessWidget {
  const ConversationsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        final meId = auth.currentApplicant?.id;
        return BlocBuilder<MessagesBloc, MessagesState>(
          builder: (context, state) {
            if (state.conversations.isEmpty) {
          return const EmptyState(
            icon: Icons.chat_outlined,
            title: 'No conversations yet',
            subtitle: 'Open Contacts and pick someone to start chatting.',
          );
            }
            return ListView.separated(
          itemCount: state.conversations.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final conversation = state.conversations[index];
            final initials = applicantInitials(
              conversation.peerName,
              conversation.peerEmail,
            );
            final time = formatMessageTime(conversation.lastTime);
            final peerLabel = conversation.peerName.isNotEmpty
                ? conversation.peerName
                : conversation.peerEmail;
            final peer = Applicant()
              ..id = conversation.peerId
              ..name = conversation.peerName
              ..email = conversation.peerEmail;
            final unread = conversation.unreadCount;
            final titleStyle = unread > 0
                ? Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)
                : null;

            return ListTile(
              leading: CircleAvatar(child: Text(initials)),
              title: Text(peerLabel, style: titleStyle),
              subtitle: Text(
                conversation.previewFor(
                  currentUserId: meId,
                  peerLabel: peerLabel,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: unread > 0
                    ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        )
                    : null,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (time.isNotEmpty)
                    Text(time, style: Theme.of(context).textTheme.labelSmall),
                  if (unread > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Badge(
                        label: Text(unread > 99 ? '99+' : '$unread'),
                      ),
                    )
                  else
                    const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              onTap: () => navigation.push(ChatPage(peer: peer)),
            );
          },
        );
          },
        );
      },
    );
  }
}