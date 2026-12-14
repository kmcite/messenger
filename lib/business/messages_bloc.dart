import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/models/conversation_summary.dart';
import 'package:messenger/models/message.dart';
import 'package:messenger/repositories/messages_repository.dart';

// --- Events ---

abstract class MessagesEvent extends Equatable {
  const MessagesEvent();

  @override
  List<Object?> get props => [];
}

class MessagesStarted extends MessagesEvent {
  const MessagesStarted(this.contacts, this.currentUserId);

  final List<Applicant> contacts;
  final int? currentUserId;

  @override
  List<Object?> get props => [contacts, currentUserId];
}

class MessagesContactsUpdated extends MessagesEvent {
  const MessagesContactsUpdated(this.contacts, this.currentUserId);

  final List<Applicant> contacts;
  final int? currentUserId;

  @override
  List<Object?> get props => [contacts, currentUserId];
}

class ThreadMessageSubmitted extends MessagesEvent {
  const ThreadMessageSubmitted({
    required this.recipientId,
    required this.text,
    required this.senderId,
  });

  final int recipientId;
  final String text;
  final int senderId;

  @override
  List<Object?> get props => [recipientId, text, senderId];
}

class GlobalMessageDraftSubmitted extends MessagesEvent {
  const GlobalMessageDraftSubmitted({
    required this.senderId,
    required this.text,
  });

  final int senderId;
  final String text;

  @override
  List<Object?> get props => [senderId, text];
}

class MessageRemoved extends MessagesEvent {
  const MessageRemoved(this.message, this.contacts, this.currentUserId);

  final Message message;
  final List<Applicant> contacts;
  final int? currentUserId;

  @override
  List<Object?> get props => [message, contacts, currentUserId];
}

class GlobalMessageRemoved extends MessagesEvent {
  const GlobalMessageRemoved(this.message);

  final Message message;

  @override
  List<Object?> get props => [message];
}

class DirectThreadOpened extends MessagesEvent {
  const DirectThreadOpened(this.peerId, this.currentUserId);

  final int peerId;
  final int currentUserId;

  @override
  List<Object?> get props => [peerId, currentUserId];
}

class GlobalBroadcastOpened extends MessagesEvent {
  const GlobalBroadcastOpened(this.currentUserId);

  final int currentUserId;

  @override
  List<Object?> get props => [currentUserId];
}

// --- State ---

class MessagesState extends Equatable {
  const MessagesState({
    this.directMessages = const [],
    this.globalMessages = const [],
    this.conversations = const [],
  });

  final List<Message> directMessages;
  final List<Message> globalMessages;
  final List<ConversationSummary> conversations;

  int unreadGlobalCount(int userId) =>
      globalMessages.where((m) => m.isUnreadFor(userId)).length;

  List<Message> threadWith(int currentUserId, int peerId) {
    return directMessages
        .where(
          (m) {
            if (m.isGlobal) return false;
            final sender = m.senderId;
            final recipient = m.recipientId;
            if (sender == null || recipient == null) return false;
            return (sender == currentUserId && recipient == peerId) ||
                (sender == peerId && recipient == currentUserId);
          },
        )
        .toList()
      ..sort((a, b) {
        final at = a.time ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bt = b.time ?? DateTime.fromMillisecondsSinceEpoch(0);
        return at.compareTo(bt);
      });
  }

  MessagesState copyWith({
    List<Message>? directMessages,
    List<Message>? globalMessages,
    List<ConversationSummary>? conversations,
  }) {
    return MessagesState(
      directMessages: directMessages ?? this.directMessages,
      globalMessages: globalMessages ?? this.globalMessages,
      conversations: conversations ?? this.conversations,
    );
  }

  @override
  List<Object?> get props =>
      [directMessages, globalMessages, conversations];
}

// --- Bloc ---

class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  MessagesBloc(this._repository) : super(const MessagesState()) {
    on<MessagesStarted>(_onReload);
    on<MessagesContactsUpdated>(_onReload);
    on<ThreadMessageSubmitted>(_onThreadMessageSubmitted);
    on<GlobalMessageDraftSubmitted>(_onGlobalMessageDraftSubmitted);
    on<MessageRemoved>(_onMessageRemoved);
    on<GlobalMessageRemoved>(_onGlobalMessageRemoved);
    on<DirectThreadOpened>(_onDirectThreadOpened);
    on<GlobalBroadcastOpened>(_onGlobalBroadcastOpened);
  }

  final MessagesRepository _repository;
  List<Applicant> _contacts = const [];
  int? _currentUserId;

  Future<void> _onReload(
    MessagesEvent event,
    Emitter<MessagesState> emit,
  ) async {
    final contacts = switch (event) {
      MessagesStarted(:final contacts) => contacts,
      MessagesContactsUpdated(:final contacts) => contacts,
      _ => _contacts,
    };
    final currentUserId = switch (event) {
      MessagesStarted(:final currentUserId) => currentUserId,
      MessagesContactsUpdated(:final currentUserId) => currentUserId,
      _ => _currentUserId,
    };
    _contacts = contacts;
    _currentUserId = currentUserId;

    final loaded = await _repository.loadAll();
    final conversations = _buildConversations(
      contacts,
      loaded.direct,
      currentUserId,
    );
    emit(
      MessagesState(
        directMessages: loaded.direct,
        globalMessages: loaded.global,
        conversations: conversations,
      ),
    );
  }

  Future<void> _onThreadMessageSubmitted(
    ThreadMessageSubmitted event,
    Emitter<MessagesState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    await _repository.addDirectMessage(
      Message()
        ..message = text
        ..senderId = event.senderId
        ..recipientId = event.recipientId
        ..time = DateTime.now()
        ..read = false,
    );
    add(MessagesContactsUpdated(_contacts, _currentUserId));
  }

  Future<void> _onGlobalMessageDraftSubmitted(
    GlobalMessageDraftSubmitted event,
    Emitter<MessagesState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    await _repository.addGlobalMessage(
      Message()
        ..message = text
        ..senderId = event.senderId
        ..time = DateTime.now(),
    );
    final loaded = await _repository.loadAll();
    emit(state.copyWith(globalMessages: loaded.global));
  }

  Future<void> _onMessageRemoved(
    MessageRemoved event,
    Emitter<MessagesState> emit,
  ) async {
    await _repository.removeMessage(event.message);
    add(
      MessagesContactsUpdated(
        event.contacts,
        event.currentUserId,
      ),
    );
  }

  Future<void> _onGlobalMessageRemoved(
    GlobalMessageRemoved event,
    Emitter<MessagesState> emit,
  ) async {
    await _repository.removeMessage(event.message);
    final loaded = await _repository.loadAll();
    emit(state.copyWith(globalMessages: loaded.global));
  }

  Future<void> _onDirectThreadOpened(
    DirectThreadOpened event,
    Emitter<MessagesState> emit,
  ) async {
    await _repository.markDirectThreadRead(
      currentUserId: event.currentUserId,
      peerId: event.peerId,
    );
    add(MessagesContactsUpdated(_contacts, _currentUserId));
  }

  Future<void> _onGlobalBroadcastOpened(
    GlobalBroadcastOpened event,
    Emitter<MessagesState> emit,
  ) async {
    await _repository.markGlobalReadForUser(event.currentUserId);
    final loaded = await _repository.loadAll();
    emit(state.copyWith(globalMessages: loaded.global));
  }

  List<ConversationSummary> _buildConversations(
    List<Applicant> contacts,
    List<Message> direct,
    int? currentUserId,
  ) {
    if (currentUserId == null) return [];
    final peers = contacts.where((a) => a.id != currentUserId).toList();
    final summaries = <ConversationSummary>[];
    for (final peer in peers) {
      final thread = _repository.threadMessages(
        direct: direct,
        currentUserId: currentUserId,
        peerId: peer.id,
      );
      summaries.add(
        ConversationSummary(
          peerId: peer.id,
          peerName: peer.name,
          peerEmail: peer.email,
          lastMessage: thread.isEmpty ? null : thread.last,
          unreadCount: _repository.unreadInThread(
            direct: direct,
            currentUserId: currentUserId,
            peerId: peer.id,
          ),
        ),
      );
    }
    summaries.sort((a, b) {
      final at = a.lastTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.lastTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return summaries;
  }
}