import 'package:cipher/controllers/vault_controller.dart';
import 'package:cipher/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoriesView extends ConsumerWidget {
  const CategoriesView({super.key});

  // Removed _showAddCategoryDialog - it's now in HomeScreen

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch our new provider for categories
    final categoriesAsync = ref.watch(allCategoriesProvider);

    // FIX: Removed the Scaffold and FAB
    return categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Text(
                'No categories yet.\nTap the + button to add one!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          // Sort categories alphabetically
          categories.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Dismissible( // Allows swipe-to-delete
                key: ValueKey(category.key), // Use Hive key for unique ID
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  // Show confirmation dialog before deleting
                   return await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Category?'),
                        content: Text('Are you sure you want to delete "${category.name}"? Entries in this category will become uncategorized.'),
                        actions: [
                          TextButton(
                            child: const Text('Cancel'),
                            onPressed: () => Navigator.pop(ctx, false),
                          ),
                          TextButton(
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            onPressed: () => Navigator.pop(ctx, true),
                          ),
                        ],
                      ),
                    ) ?? false; // Return false if dialog dismissed
                },
                onDismissed: (direction) {
                  ref.read(vaultControllerProvider).deleteCategory(category);
                   ScaffoldMessenger.of(context).showSnackBar(
                     SnackBar(content: Text('Category "${category.name}" deleted')),
                   );
                },
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined, color: Colors.blueAccent), // TODO: Use category.iconName
                  title: Text(category.name),
                  onTap: () {
                     _showEditCategoryDialog(context, ref, category);
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      );
  }

  // Edit Dialog remains here
  void _showEditCategoryDialog(BuildContext context, WidgetRef ref, Category category) {
    final nameController = TextEditingController(text: category.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Category'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Category Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('Save'),
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref.read(vaultControllerProvider).updateCategory(category, name: nameController.text);
                Navigator.pop(ctx);
              }
            },
          ),
        ],
      ),
    );
  }
}