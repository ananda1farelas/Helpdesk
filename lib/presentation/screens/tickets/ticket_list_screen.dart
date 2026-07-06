import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../widgets/ticket_card.dart';

class TicketListScreen extends ConsumerWidget {
  const TicketListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsStreamProvider);
    final user = ref.watch(currentUserProvider);
    final role = user.value?['role'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tiket'),
        actions: [
          if (role != 'helpdesk')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => context.push('/create-ticket'),
            ),
        ],
      ),
      body: tickets.when(
        data: (ticketList) {
          if (ticketList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada tiket',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    role == 'user' 
                        ? 'Buat tiket baru untuk melaporkan masalah'
                        : 'Tidak ada tiket yang perlu ditangani',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  if (role == 'user') ...[
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/create-ticket'),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat Tiket'),
                    ),
                  ],
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(ticketsStreamProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ticketList.length,
              itemBuilder: (context, index) {
                final ticket = ticketList[index];
                return TicketCard(
                  ticket: ticket,
                  onTap: () => context.push('/tickets/${ticket.id}'),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text('Error: $err'),
            ],
          ),
        ),
      ),
    );
  }
}