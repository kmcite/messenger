import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/messages_bloc.dart';
import 'package:messenger/features/applicants/create_applicant.dart';
import 'package:messenger/features/messages/chat_page.dart';
import 'package:messenger/features/shared/empty_state.dart';
import 'package:messenger/features/shared/format_time.dart';
import 'package:messenger/main.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/navigation/navigation.dart';

class ApplicantsPage extends StatefulWidget {
  const ApplicantsPage({super.key});

  @override
  State<ApplicantsPage> createState() => _ApplicantsPageState();
}

class _ApplicantsPageState extends State<ApplicantsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openCreate() {
    navigation.pushDialog(const CreateContactDialog());
  }

  List<Applicant> _filterContacts(List<Applicant> contacts, String query) {
    if (query.isEmpty) return contacts;
    final lower = query.toLowerCase();
    return contacts
        .where(
          (a) =>
              a.name.toLowerCase().contains(lower) ||
              a.email.toLowerCase().contains(lower),
        )
        .toList();
  }

  String? _previewFor(
    MessagesState messages,
    int peerId, {
    required int? currentUserId,
    required String peerLabel,
  }) {
    for (final c in messages.conversations) {
      if (c.peerId == peerId) {
        return c.previewFor(
          currentUserId: currentUserId,
          peerLabel: peerLabel,
        );
      }
    }
    return null;
  }

  String _lastTimeFor(MessagesState messages, int peerId) {
    for (final c in messages.conversations) {
      if (c.peerId == peerId) return formatMessageTime(c.lastTime);
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        final myId = auth.currentApplicant?.id;
        return BlocBuilder<ApplicantsBloc, ApplicantsState>(
          builder: (context, applicantsState) {
            final contacts = applicantsState.applicants
                .where((a) => myId == null || a.id != myId)
                .toList();
            final query = _search.text.trim();
            final filtered = _filterContacts(contacts, query);

            return BlocBuilder<MessagesBloc, MessagesState>(
              builder: (context, messagesState) {
                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Contacts'),
                    actions: [
                      IconButton(
                        tooltip: 'Add contact',
                        icon: const Icon(Icons.person_add_outlined),
                        onPressed: _openCreate,
                      ),
                    ],
                  ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _openCreate,
                    icon: const Icon(Icons.add),
                    label: const Text('New contact'),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: TextField(
                          controller: _search,
                          decoration: InputDecoration(
                            hintText: 'Search contacts',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear',
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _search.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${filtered.length} contact${filtered.length == 1 ? '' : 's'}',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ),
                      Expanded(
                        child: contacts.isEmpty
                            ? const EmptyState(
                                icon: Icons.people_outline,
                                title: 'No contacts yet',
                                subtitle:
                                    'Add someone to start a direct chat.',
                              )
                            : filtered.isEmpty
                                ? const EmptyState(
                                    icon: Icons.search_off,
                                    title: 'No matches',
                                    subtitle:
                                        'Try a different name or email.',
                                  )
                                : ListView.separated(
                                    padding:
                                        const EdgeInsets.only(bottom: 88),
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final applicant = filtered[index];
                                      final initials = applicantInitials(
                                        applicant.name,
                                        applicant.email,
                                      );
                                      final peerLabel =
                                          applicant.name.isNotEmpty
                                              ? applicant.name
                                              : applicant.email;
                                      final preview =
                                          _previewFor(
                                            messagesState,
                                            applicant.id,
                                            currentUserId: myId,
                                            peerLabel: peerLabel,
                                          ) ??
                                          applicant.email;
                                      final lastTime = _lastTimeFor(
                                        messagesState,
                                        applicant.id,
                                      );

                                      return ListTile(
                                        leading: CircleAvatar(
                                          child: Text(initials),
                                        ),
                                        title: Text(
                                          applicant.name.isNotEmpty
                                              ? applicant.name
                                              : applicant.email,
                                        ),
                                        subtitle: Text(
                                          preview,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            if (lastTime.isNotEmpty)
                                              Text(
                                                lastTime,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall,
                                              ),
                                            const Icon(
                                              Icons.chat_bubble_outline,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                        onTap: () => navigation.push(
                                          ChatPage(peer: applicant),
                                        ),
                                      );
                                    },
                                  ),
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