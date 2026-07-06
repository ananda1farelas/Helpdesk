import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';

class TicketDetailScreen extends ConsumerWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticket = ref.watch(ticketDetailProvider(ticketId));
    final user = ref.watch(currentUserProvider);
    final role = user.value?['role'] as String?;
    final theme = Theme.of(context);

    return Scaffold(
      body: ticket.when(
        data: (t) {
          if (t == null) {
            return const Center(child: Text('Tiket tidak ditemukan'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                floating: false,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.chat_bubble_outline),
                    onPressed: () => context.push('/chat/$ticketId'),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _getStatusColor(t.status),
                          _getStatusColor(t.status).withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            StatusBadge(status: t.status, isLarge: true),
                            const SizedBox(height: 12),
                            Text(
                              t.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.access_time, color: Colors.white70, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Created ${_formatDate(t.createdAt)}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      _buildSection(
                        title: 'Deskripsi',
                        child: Text(
                          t.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Details Grid
                      _buildSection(
                        title: 'Detail',
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow('Kategori', t.category, Icons.folder),
                              const Divider(height: 24),
                              _buildDetailRow('Prioritas', t.priority.toUpperCase(), Icons.flag, 
                                valueColor: _getPriorityColor(t.priority)),
                              const Divider(height: 24),
                              _buildDetailRow('Lokasi', t.location ?? 'Tidak ditentukan', Icons.location_on),
                              const Divider(height: 24),
                              _buildDetailRow('Dibuat Oleh', t.creatorName ?? 'Unknown', Icons.person),
                              if (t.assignedToName != null) ...[
                                const Divider(height: 24),
                                _buildDetailRow('Ditugaskan Ke', t.assignedToName!, Icons.assignment_ind),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Attachments
                      if (t.attachmentUrls != null && t.attachmentUrls!.isNotEmpty) ...[
                        _buildSection(
                          title: 'Lampiran',
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: t.attachmentUrls!.map((url) {
                              return Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: NetworkImage(url),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Action Buttons based on role
                      if (role == 'admin' && t.status == 'open') ...[
                        _buildActionButton(
                          'Assign ke Helpdesk',
                          Icons.person_add,
                          AppTheme.primaryColor,
                          () => _showAssignDialog(context, ref, t.id),
                        ),
                      ] else if (role == 'helpdesk' && t.assignedTo == user.value?['id']) ...[
                        if (t.status == 'in_progress')
                          _buildActionButton(
                            'Tandai Selesai',
                            Icons.check_circle,
                            AppTheme.successColor,
                            () => _updateStatus(context, ref, t.id, 'resolved'),
                          ),
                        if (t.status == 'resolved')
                          _buildActionButton(
                            'Tutup Tiket',
                            Icons.close,
                            AppTheme.errorColor,
                            () => _updateStatus(context, ref, t.id, 'closed'),
                          ),
                      ],

                      const SizedBox(height: 80),
                    ],
                  ).animate().fadeIn(duration: 500.ms),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: ticket.value != null
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/chat/$ticketId'),
              backgroundColor: AppTheme.primaryColor,
              icon: const Icon(Icons.chat),
              label: const Text('Chat'),
            )
          : null,
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppTheme.primaryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  void _showAssignDialog(BuildContext context, WidgetRef ref, String ticketId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return FutureBuilder(
            future: Supabase.instance.client
                .from('profiles')
                .select()
                .eq('role', 'helpdesk')
                .eq('is_active', true),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final helpdesks = snapshot.data as List<dynamic>;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Pilih Helpdesk',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: helpdesks.length,
                        itemBuilder: (context, index) {
                          final hd = helpdesks[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                              child: Text(
                                (hd['full_name'] as String).substring(0, 1).toUpperCase(),
                                style: const TextStyle(color: AppTheme.primaryColor),
                              ),
                            ),
                            title: Text(hd['full_name']),
                            subtitle: Text(hd['department'] ?? 'Helpdesk'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              ref.read(ticketNotifierProvider.notifier)
                                  .assignTicket(ticketId, hd['id'] as String);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tiket berhasil di-assign!')),
                              );
                            },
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
      ),
    );
  }

  void _updateStatus(BuildContext context, WidgetRef ref, String ticketId, String status) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi'),
        content: Text('Apakah Anda yakin ingin mengubah status menjadi ${status == 'resolved' ? 'Selesai' : 'Ditutup'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(ticketNotifierProvider.notifier).updateStatus(ticketId, status);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Status diubah menjadi ${status == 'resolved' ? 'Selesai' : 'Ditutup'}'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open': return AppTheme.infoColor;
      case 'in_progress': return AppTheme.warningColor;
      case 'resolved': return AppTheme.successColor;
      case 'closed': return Colors.grey;
      default: return AppTheme.primaryColor;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'urgent': return AppTheme.errorColor;
      case 'high': return Colors.orange;
      case 'medium': return AppTheme.warningColor;
      case 'low': return AppTheme.successColor;
      default: return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isLarge; // 1. Tambahkan variabel isLarge

  const StatusBadge({
    super.key, 
    required this.status,
    this.isLarge = false, // 2. Tambahkan di constructor (default false)
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label = status.toUpperCase();

    // Menentukan warna berdasarkan status tiket
    switch (status.toLowerCase()) {
      case 'open':
        color = Colors.blue;
        break;
      case 'in_progress':
        color = Colors.orange;
        label = 'IN PROGRESS';
        break;
      case 'resolved':
      case 'closed':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      // 3. Ubah padding agar lebih besar jika isLarge bernilai true
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 16.0 : 12.0, 
        vertical: isLarge ? 8.0 : 6.0,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        // 4. Ubah ukuran font agar lebih besar jika isLarge bernilai true
        style: TextStyle(
          color: color,
          fontSize: isLarge ? 16.0 : 12.0, 
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}