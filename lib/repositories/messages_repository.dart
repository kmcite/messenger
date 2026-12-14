import 'package:messenger/models/message.dart';
import 'package:messenger/utils/storage.dart';
import 'package:shared_database/shared_database.dart';

class MessagesRepository {
  Future<void> ensureReady() async {
    await SharedDatabase.open();
    await SharedDatabase.ensureCollection(messagesCollection);
  }

  Future<({List<Message> direct, List<Message> global})> loadAll() async {
    await ensureReady();
    final records = await SharedDatabase.getAll(messagesCollection);
    final direct = <Message>[];
    final global = <Message>[];
    for (final record in records) {
      final message = _fromRecord(record);
      if (message.isGlobal) {
        global.add(message);
      } else {
        direct.add(message);
      }
    }
    global.sort(_byTime);
    return (direct: direct, global: global);
  }

  static int _byTime(Message a, Message b) {
    final at = a.time ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bt = b.time ?? DateTime.fromMillisecondsSinceEpoch(0);
    return at.compareTo(bt);
  }

  List<Message> threadMessages({
    required List<Message> direct,
    required int currentUserId,
    required int peerId,
  }) {
    return direct
        .where(
          (m) => _isInThread(m, currentUserId: currentUserId, peerId: peerId),
        )
        .toList()
      ..sort((a, b) {
        final at = a.time ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bt = b.time ?? DateTime.fromMillisecondsSinceEpoch(0);
        return at.compareTo(bt);
      });
  }

  bool _isInThread(
    Message message, {
    required int currentUserId,
    required int peerId,
  }) {
    if (message.isGlobal) return false;
    final sender = message.senderId;
    final recipient = message.recipientId;
    if (sender == null || recipient == null) return false;
    return (sender == currentUserId && recipient == peerId) ||
        (sender == peerId && recipient == currentUserId);
  }

  Future<void> markDirectThreadRead({
    required int currentUserId,
    required int peerId,
  }) async {
    await ensureReady();
    final records = await SharedDatabase.getAll(messagesCollection);
    for (final record in records) {
      final message = _fromRecord(record);
      if (message.isGlobal) continue;
      if (!_isInThread(
        message,
        currentUserId: currentUserId,
        peerId: peerId,
      )) {
        continue;
      }
      if (message.recipientId == currentUserId && !message.read) {
        message.read = true;
        await SharedDatabase.put(
          messagesCollection,
          message.toJson(),
          id: message.storageId,
        );
      }
    }
  }

  Future<void> markGlobalReadForUser(int userId) async {
    await ensureReady();
    final records = await SharedDatabase.getAll(messagesCollection);
    for (final record in records) {
      final message = _fromRecord(record);
      if (!message.isGlobal) continue;
      if (message.readByUserIds.contains(userId)) continue;
      message.readByUserIds = [...message.readByUserIds, userId];
      await SharedDatabase.put(
        messagesCollection,
        message.toJson(),
        id: message.storageId,
      );
    }
  }

  int unreadInThread({
    required List<Message> direct,
    required int currentUserId,
    required int peerId,
  }) {
    return threadMessages(
      direct: direct,
      currentUserId: currentUserId,
      peerId: peerId,
    ).where((m) => m.isUnreadFor(currentUserId)).length;
  }

  Future<void> addDirectMessage(Message message) async {
    await ensureReady();
    message.isGlobal = false;
    message.read = false;
    if (message.id == 0) {
      message.id = await _nextLocalId(directOnly: true);
    }
    message.storageId = await SharedDatabase.put(
      messagesCollection,
      message.toJson(),
      id: message.storageId,
    );
  }

  Future<void> addGlobalMessage(Message message) async {
    await ensureReady();
    message.isGlobal = true;
    message.recipientId = null;
    final senderId = message.senderId;
    if (senderId != null) {
      message.readByUserIds = [senderId];
    }
    if (message.id == 0) {
      message.id = await _nextLocalId(globalOnly: true);
    }
    message.storageId = await SharedDatabase.put(
      messagesCollection,
      message.toJson(),
      id: message.storageId,
    );
  }

  Future<bool> removeMessage(Message message) async {
    if (message.storageId == null) return false;
    await SharedDatabase.removeById(messagesCollection, message.storageId!);
    return true;
  }

  Future<int> _nextLocalId({bool directOnly = false, bool globalOnly = false}) async {
    final loaded = await loadAll();
    final List<Message> source;
    if (directOnly) {
      source = loaded.direct;
    } else if (globalOnly) {
      source = loaded.global;
    } else {
      source = [...loaded.direct, ...loaded.global];
    }
    if (source.isEmpty) return 1;
    return source.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;
  }

  Message _fromRecord(SharedRecord record) {
    final message = Message.fromJson(record.data);
    message.storageId = record.id;
    return message;
  }
}