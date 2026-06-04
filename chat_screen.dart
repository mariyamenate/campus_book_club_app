import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club.dart';
import '../models/message.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final Club club;
  const ChatScreen({super.key, required this.club});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<Message> _messages = [];
  RealtimeChannel? _channel;

  @override
  void initState() { super.initState(); _loadMessages(); _subscribe(); }

  @override
  void dispose() { _channel?.unsubscribe(); _ctrl.dispose(); _scrollCtrl.dispose(); super.dispose(); }

  Future<void> _loadMessages() async {
    final msgs = await ChatService.getMessages(widget.club.id);
    if (mounted) setState(() => _messages = msgs);
    _scrollToBottom();
  }

  void _subscribe() {
    _channel = ChatService.subscribeToMessages(clubId: widget.club.id, onNewMessage: (msg) {
      if (mounted) { setState(() => _messages.add(msg)); _scrollToBottom(); }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _send() async {
    final content = _ctrl.text.trim();
    if (content.isEmpty) return;
    _ctrl.clear();
    await ChatService.sendMessage(clubId: widget.club.id, content: content);
  }

  @override
  Widget build(BuildContext context) {
    final myId = AuthService.currentUser?.id;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.club.name)),
      body: Column(children: [
        Expanded(child: ListView.builder(
          controller: _scrollCtrl, padding: const EdgeInsets.all(12), itemCount: _messages.length,
          itemBuilder: (ctx, i) {
            final msg = _messages[i];
            final isMe = msg.userId == myId;
            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                decoration: BoxDecoration(
                  color: isMe ? theme.colorScheme.primary : theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (!isMe && msg.senderName != null) Text(msg.senderName!, style: TextStyle(fontSize: 11, color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                  Text(msg.content, style: TextStyle(color: isMe ? Colors.white : null)),
                ]),
              ),
            );
          },
        )),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor))),
          child: Row(children: [
            Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'Type a message...', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)), onSubmitted: (_) => _send())),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
          ]),
        ),
      ]),
    );
  }
}
