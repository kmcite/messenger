import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';
import 'package:messenger/features/applicants/applicants_page.dart';
import 'package:messenger/features/messages/conversations_list.dart';
import 'package:messenger/features/messages/global_messages.dart';
import 'package:messenger/features/settings/settings_page.dart';
import 'package:messenger/main.dart';
import 'package:messenger/navigation/navigation.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.currentApplicant?.name != current.currentApplicant?.name,
      builder: (context, auth) {
        final name = auth.currentApplicant?.name;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chats'),
                if (name != null && name.isNotEmpty)
                  Text(
                    name,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
            actions: [
              BlocBuilder<MessagesBloc, MessagesState>(
                builder: (context, messages) {
                  final meId = auth.currentApplicant?.id;
                  final unread = meId == null
                      ? 0
                      : messages.unreadGlobalCount(meId);
                  return IconButton(
                    tooltip: unread > 0
                        ? 'Broadcast ($unread unread)'
                        : 'Broadcast',
                    onPressed: () =>
                        navigation.push(const GlobalMessages()),
                    icon: unread > 0
                        ? Badge(
                            label: Text(unread > 99 ? '99+' : '$unread'),
                            child: const Icon(Icons.public),
                          )
                        : const Icon(Icons.public),
                  );
                },
              ),
              IconButton(
                tooltip: 'Contacts',
                icon: const Icon(Icons.people_outline),
                onPressed: () => navigation.push(const ApplicantsPage()),
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => navigation.push(const SettingsPage()),
              ),
            ],
          ),
          body: const SafeArea(
            top: false,
            child: ConversationsList(),
          ),
        );
      },
    );
  }
}