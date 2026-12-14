import 'package:equatable/equatable.dart';
import 'package:messenger/models/message.dart';

class ConversationSummary extends Equatable {
  const ConversationSummary({
    required this.peerId,
    required this.peerName,
    required this.peerEmail,
    this.lastMessage,
    this.unreadCount = 0,
  });

  final int peerId;
  final String peerName;
  final String peerEmail;
  final Message? lastMessage;
  final int unreadCount;

  String previewFor({required int? currentUserId, required String peerLabel}) {
    final msg = lastMessage;
    if (msg == null || msg.message.isEmpty) return 'No messages yet';
    final senderLabel = _senderPrefix(
      message: msg,
      currentUserId: currentUserId,
      peerLabel: peerLabel,
    );
    if (senderLabel.isEmpty) return msg.message;
    return '$senderLabel: ${msg.message}';
  }

  static String _senderPrefix({
    required Message message,
    required int? currentUserId,
    required String peerLabel,
  }) {
    if (currentUserId != null && message.senderId == currentUserId) {
      return 'You';
    }
    if (message.senderId == null) return '';
    return peerLabel;
  }

  DateTime? get lastTime => lastMessage?.time;

  String get preview => previewFor(currentUserId: null, peerLabel: peerName);

  @override
  List<Object?> get props =>
      [peerId, peerName, peerEmail, lastMessage, unreadCount];
}