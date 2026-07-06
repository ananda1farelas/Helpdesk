import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../config/theme.dart';

final supabase = Supabase.instance.client;

final chatMessagesProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, ticketId) {
  return supabase
      .from('comments')
      .stream(primaryKey: ['id'])
      .eq('ticket_id', ticketId)
      .order('created_at', ascending: true)
      .asyncMap((data) async {
        final enriched = <Map<String, dynamic>>[];
        for (final msg in data) {
          final profile = await supabase
              .from('profiles')
              .select('full_name, role, avatar_url')
              .eq('id', msg['sender_id'])
              .maybeSingle();
          
          enriched.add({
            ...msg,
            'profiles': profile ?? {'full_name': 'User', 'role': 'user', 'avatar_url': null},
          });
        }
        return enriched;
      });
});

class ChatScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const ChatScreen({super.key, required this.ticketId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    _messageController.clear();
    
    try {
      final user = supabase.auth.currentUser!;
      final profile = await supabase
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .single();

      await supabase.from('comments').insert({
        'ticket_id': widget.ticketId,
        'sender_id': user.id,
        'sender_name': profile['full_name'],
        'sender_role': profile['role'],
        'message': message,
      });
      
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider(widget.ticketId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diskusi Tiket'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              data: (msgList) {
                if (msgList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text('Belum ada pesan', style: TextStyle(color: Colors.grey.shade600)),
                        const SizedBox(height: 8),
                        Text('Mulai diskusi tentang tiket ini', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: msgList.length,
                  itemBuilder: (context, index) {
                    final msg = msgList[index];
                    final isMe = msg['sender_id'] == supabase.auth.currentUser?.id;
                    
                    return _ChatBubble(
                      message: msg['message'] as String,
                      isMe: isMe,
                      senderName: msg['sender_name'] as String? ?? msg['profiles']?['full_name'] as String? ?? 'User',
                      senderRole: msg['sender_role'] as String? ?? msg['profiles']?['role'] as String? ?? 'user',
                      time: DateTime.parse(msg['created_at'] as String),
                      avatarUrl: msg['profiles']?['avatar_url'] as String?,
                    ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.attach_file), onPressed: () {}),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        filled: true,
                        fillColor: theme.brightness == Brightness.dark ? AppTheme.darkSurface : Colors.grey.shade100,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final String senderName;
  final String senderRole;
  final DateTime time;
  final String? avatarUrl;

  const _ChatBubble({
    required this.message,
    required this.isMe,
    required this.senderName,
    required this.senderRole,
    required this.time,
    this.avatarUrl,
  });

  Color get _roleColor {
    switch (senderRole) {
      case 'admin': return AppTheme.errorColor;
      case 'helpdesk': return AppTheme.warningColor;
      default: return AppTheme.infoColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(left: isMe ? 64 : 0, right: isMe ? 0 : 64, bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isMe) ...[
              CircleAvatar(
                radius: 16,
                backgroundColor: _roleColor.withValues(alpha: 0.2),
                backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
                child: avatarUrl == null
                    ? Text(senderName[0].toUpperCase(), style: TextStyle(color: _roleColor, fontSize: 12, fontWeight: FontWeight.bold))
                    : null,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(senderName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: _roleColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                            child: Text(senderRole.toUpperCase(), style: TextStyle(fontSize: 9, color: _roleColor, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isMe ? const LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]) : null,
                      color: isMe ? null : theme.cardColor,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 20 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 20),
                      ),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Text(
                      message,
                      style: TextStyle(color: isMe ? Colors.white : theme.textTheme.bodyLarge?.color, fontSize: 14, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                ],
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 8),
              CircleAvatar(radius: 16, backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2), child: const Icon(Icons.person, size: 16, color: AppTheme.primaryColor)),
            ],
          ],
        ),
      ),
    );
  }
}