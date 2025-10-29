import 'package:cipher/controllers/vault_controller.dart';
import 'package:cipher/models/entry.dart';
import 'package:cipher/views/home/edit_entry_screen.dart'; // <-- Add Import
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EntryDetailScreen extends ConsumerWidget {
  final Entry entry;
  const EntryDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch our provider to decrypt the password
    final decryptedPasswordAsync = ref.watch(decryptedPasswordProvider(entry));

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              // FIX: Navigate to Edit screen, passing the current entry
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditEntryScreen(entry: entry),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              // Show delete confirmation
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Entry?'),
                  content: Text('Are you sure you want to delete "${entry.title}"?'),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    TextButton(
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        ref.read(vaultControllerProvider).deleteEntry(entry);
                        Navigator.pop(ctx); // Close dialog
                        Navigator.pop(context); // Go back to home
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildDetailRow(context, 'Username', entry.username),
          _buildDetailRow(
            context,
            'Password',
            decryptedPasswordAsync.when(
              data: (password) => password,
              loading: () => 'Decrypting...',
              error: (e, s) => 'Error!',
            ),
            isSensitive: true,
          ),
          if (entry.url != null && entry.url!.isNotEmpty)
            _buildDetailRow(context, 'URL', entry.url!),
          if (entry.notes != null && entry.notes!.isNotEmpty)
            _buildDetailRow(context, 'Notes', entry.notes!),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String title, String value, {bool isSensitive = false}) {
    // Keep track of visibility state
    final isVisible = ValueNotifier<bool>(!isSensitive); 

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                // Use ValueListenableBuilder to react to visibility changes
                child: ValueListenableBuilder<bool>(
                  valueListenable: isVisible,
                  builder: (context, visible, child) {
                     return Text(
                      visible ? value : '●' * value.length,
                      style: const TextStyle(fontSize: 18),
                    );
                  }
                ),
              ),
              // Only show visibility toggle for sensitive fields
              if (isSensitive)
                IconButton(
                  icon: ValueListenableBuilder<bool>(
                     valueListenable: isVisible,
                     builder: (context, visible, child) {
                        return Icon(visible ? Icons.visibility_off : Icons.visibility, size: 20);
                     }
                  ),
                  onPressed: () => isVisible.value = !isVisible.value,
                ),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$title copied to clipboard')),
                  );
                },
              ),
            ],
          ),
          const Divider(),
        ],
      ),
    );
  }
}