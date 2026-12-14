String formatMessageTime(DateTime? time) {
  if (time == null) return '';
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String applicantDisplayName(String name, String email) {
  if (name.trim().isNotEmpty) return name.trim();
  return email;
}

String applicantInitials(String name, String email) {
  final trimmed = name.trim();
  if (trimmed.isNotEmpty) {
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
  if (email.isNotEmpty) return email.substring(0, 1).toUpperCase();
  return '?';
}