import 'package:cipher/controllers/vault_controller.dart';
import 'package:cipher/views/home/entry_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AllEntriesView extends ConsumerWidget {
  const AllEntriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch our new provider that streams the list of entries
    final entriesAsync = ref.watch(allEntriesProvider);

    return entriesAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return const Center( /* ... unchanged empty state ... */ 
            child: Text(
              'No entries yet.\nTap the + button to add one!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        // Sort entries by most recent
        entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            // --- Get Category Name (NEW) ---
            final category = ref.read(vaultControllerProvider).getCategoryByKey(entry.categoryKey);
            final subtitleText = category != null 
                ? '${entry.username} - ${category.name}' 
                : entry.username;
            // --- END Get Category Name ---
            
            return ListTile(
              leading: const Icon(Icons.vpn_key_outlined, color: Colors.blueAccent),
              title: Text(entry.title),
              subtitle: Text(subtitleText), // <-- Use updated subtitle
              onTap: () {
                // Navigate to the detail screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EntryDetailScreen(entry: entry),
                  ),
                );
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}