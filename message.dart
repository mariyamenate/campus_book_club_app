class Message {
  final String id;
  final String clubId;
  final String userId;
  final String content;
  final DateTime createdAt;
  final String? senderName;

  Message({required this.id, required this.clubId, required this.userId, required this.content, required this.createdAt, this.senderName});

  factory Message.fromMap(Map<String, dynamic> map) => Message(
    id: map['id'], clubId: map['club_id'], userId: map['user_id'],
    content: map['content'], createdAt: DateTime.parse(map['created_at']),
    senderName: map['profiles']?['name'],
  );
}
