import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';

class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedCategory = 'IT Support';
  String _selectedPriority = 'medium';

  final List<String> _categories = [
    'IT Support',
    'Hardware',
    'Software',
    'Network',
    'Lainnya',
  ];

  final List<Map<String, dynamic>> _priorities = [
    {'value': 'low', 'label': 'Rendah', 'color': AppTheme.successColor},
    {'value': 'medium', 'label': 'Sedang', 'color': AppTheme.warningColor},
    {'value': 'high', 'label': 'Tinggi', 'color': Colors.orange},
    {'value': 'urgent', 'label': 'Darurat', 'color': AppTheme.errorColor},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(ticketNotifierProvider.notifier).createTicket(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory,
          priority: _selectedPriority,
          location: _locationController.text.trim().isEmpty 
              ? null 
              : _locationController.text.trim(),
        );

    if (!mounted) return;

    final state = ref.read(ticketNotifierProvider);
    state.whenOrNull(
      data: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tiket berhasil dibuat!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        context.pop();
      },
      error: (err, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $err'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final role = user.value?['role'] as String?;
    final ticketState = ref.watch(ticketNotifierProvider);
    final theme = Theme.of(context);

    // Kalo admin, gak boleh buat tiket
    if (role == 'admin') {
      return Scaffold(
        appBar: AppBar(title: const Text('Buat Tiket')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.block, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text(
                'Admin tidak dapat membuat tiket',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Silakan kembali ke dashboard',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Tiket Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              validator: (v) => v?.isEmpty == true ? 'Judul tidak boleh kosong' : null,
              decoration: const InputDecoration(
                labelText: 'Judul Tiket',
                hintText: 'Contoh: Laptop tidak bisa nyala',
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.folder),
              ),
              items: _categories.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedCategory = v!),
            ),
            const SizedBox(height: 16),

            // Priority
            Text(
              'Prioritas',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _priorities.map((p) {
                final isSelected = _selectedPriority == p['value'];
                return ChoiceChip(
                  label: Text(p['label']),
                  selected: isSelected,
                  selectedColor: (p['color'] as Color).withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? p['color'] : theme.textTheme.bodyMedium?.color,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  onSelected: (_) => setState(() => _selectedPriority = p['value']),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              validator: (v) => v?.isEmpty == true ? 'Deskripsi tidak boleh kosong' : null,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Masalah',
                hintText: 'Jelaskan masalah yang Anda alami secara detail...',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            // Location
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Lokasi (Opsional)',
                hintText: 'Contoh: Ruang Dosen Lt. 2',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 24),

            // Attachment (placeholder)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(Icons.cloud_upload, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    'Upload Lampiran',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fitur upload akan segera hadir',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: ticketState.isLoading ? null : _submit,
                child: ticketState.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Kirim Tiket',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}