import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../config/theme.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';

final supabase = Supabase.instance.client;

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    _markAllAsRead();
  }

  Future<void> _markAllAsRead() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', user.id)
        .eq('is_read', false);
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final notifications = ref.watch(notificationsStreamProvider);

    return userAsync.when(
      data: (userData) {
        final role = userData?['role']?.toString().toLowerCase() ?? 'user';

        return Scaffold(
          appBar: AppBar(
            title: Text(_getTitle(role)), // ⭐ Judul beda per role
            actions: [
              TextButton(
                onPressed: _markAllAsRead,
                child: const Text('Tandai Dibaca'),
              ),
            ],
          ),
          body: notifications.when(
            data: (list) {
              // ⭐ Filter notifikasi berdasarkan role
              final filtered = _filterByRole(list, role);
              
              if (filtered.isEmpty) {
                return _buildEmptyState(role); // ⭐ Empty state beda per role
              }

              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final notif = filtered[index];
                  return _NotificationTile(
                    notif: notif,
                    role: role, // ⭐ Pass role buat styling
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const Scaffold(
        body: Center(child: Text('Error')),
      ),
    );
  }

  // ⭐ Judul beda per role
  String _getTitle(String role) {
    switch (role) {
      case 'admin': return 'Notifikasi Admin';
      case 'helpdesk': return 'Notifikasi Helpdesk';
      default: return 'Notifikasi Saya';
    }
  }

  // ⭐ Filter notifikasi beda per role
  List<Map<String, dynamic>> _filterByRole(List<Map<String, dynamic>> list, String role) {
    switch (role) {
      case 'admin':
        return list.where((n) => 
          n['type'] == 'ticket_created_admin'
        ).toList();
      case 'helpdesk':
        return list.where((n) => 
          n['type'] == 'ticket_assigned_helpdesk' ||
          n['type'] == 'new_comment_helpdesk'
        ).toList();
      case 'user':
      default:
        return list.where((n) => 
          n['type'] == 'ticket_created_user' ||
          n['type'] == 'ticket_assigned_user' ||
          n['type'] == 'ticket_status_changed' ||
          n['type'] == 'ticket_closed_user' ||
          n['type'] == 'new_comment_user'
        ).toList();
    }
  }

  // ⭐ Empty state beda per role
  Widget _buildEmptyState(String role) {
    final messages = {
      'admin': ('Belum ada tiket masuk', Icons.inbox),
      'helpdesk': ('Belum ada tiket ditugaskan', Icons.assignment_ind),
      'user': ('Belum ada notifikasi', Icons.notifications_off),
    };
    
    final msg = messages[role] ?? messages['user']!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(msg.$2, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(msg.$1),
        ],
      ),
    );
  }
}

// ⭐ Widget tile beda per role
class _NotificationTile extends StatelessWidget {
  final Map<String, dynamic> notif;
  final String role;

  const _NotificationTile({required this.notif, required this.role});

  @override
  Widget build(BuildContext context) {
    final isRead = notif['is_read'] ?? true;
    final type = notif['type'] as String?;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isRead
            ? Colors.grey.shade200
            : _getColor(type, role).withValues(alpha: 0.2),
        child: Icon(
          _getIcon(type, role),
          color: isRead ? Colors.grey : _getColor(type, role),
        ),
      ),
      title: Text(
        notif['title'] ?? 'Notifikasi',
        style: TextStyle(
          fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: Text(notif['body'] ?? ''),
      trailing: Text(
        _formatTime(notif['created_at']),
        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
      ),
      tileColor: isRead ? null : _getColor(type, role).withValues(alpha: 0.05),
      onTap: () {
        supabase
            .from('notifications')
            .update({'is_read': true})
            .eq('id', notif['id']);

        final ticketId = notif['ticket_id'] as String?;
        if (ticketId != null) {
          context.push('/tickets/$ticketId');
        }
      },
    );
  }

  Color _getColor(String? type, String role) {
    switch (role) {
      case 'admin': return AppTheme.errorColor;
      case 'helpdesk': return AppTheme.warningColor;
      case 'user': return AppTheme.successColor;
      default: return AppTheme.primaryColor;
    }
  }

  IconData _getIcon(String? type, String role) {
    switch (type) {
      case 'ticket_created_user': return Icons.check_circle;
      case 'ticket_assigned_user': return Icons.engineering;
      case 'ticket_status_changed': return Icons.update;
      case 'ticket_closed_user': return Icons.done_all;
      case 'new_comment_user': return Icons.message;
      case 'ticket_created_admin': return Icons.notification_important;
      case 'ticket_assigned_helpdesk': return Icons.assignment_ind;
      case 'new_comment_helpdesk': return Icons.chat;
      default: return Icons.notifications;
    }
  }

  String _formatTime(String? createdAt) {
    if (createdAt == null) return '';
    final dt = DateTime.parse(createdAt);
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}j';
    if (diff.inDays < 7) return '${diff.inDays}h';
    return '${dt.day}/${dt.month}';
  }
}