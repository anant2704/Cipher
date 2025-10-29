import 'package:cipher/controllers/auth_controller.dart';
import 'package:cipher/controllers/vault_controller.dart'; // Needed for Add Category Dialog
import 'package:cipher/views/home/add_entry_screen.dart';
import 'package:cipher/views/home/widgets/all_entries_view.dart';
import 'package:cipher/views/home/widgets/categories_view.dart'; // Already imported, but good to check
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// FIX: Convert to StatefulWidget to track tab index
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin { // Add mixin
  late TabController _tabController;
  int _currentIndex = 0; // State variable to hold the current tab index

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Listen to tab changes
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        // Handle programmatic changes if any in future
      } else {
         // Update state when user taps or swipes
        setState(() {
          _currentIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(() {}); // Clean up listener
    _tabController.dispose();
    super.dispose();
  }

  // --- Helper to show Add Category Dialog (moved from CategoriesView) ---
  void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Category'),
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
            child: const Text('Add'),
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                ref.read(vaultControllerProvider).addCategory(name: nameController.text);
                Navigator.pop(ctx);
              }
            },
          ),
        ],
      ),
    );
  }
 // --- End Helper ---


  @override
  Widget build(BuildContext context) {
    // No need for DefaultTabController anymore
    return Scaffold(
        appBar: AppBar(
          title: const Text('Your Vault'),
          actions: [
            IconButton(
              icon: const Icon(Icons.lock),
              tooltip: 'Lock Vault',
              onPressed: () {
                ref.read(authControllerProvider).lockVault();
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController, // Assign controller
            tabs: const [
              Tab(icon: Icon(Icons.list), text: 'All Entries'),
              Tab(icon: Icon(Icons.category), text: 'Categories'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController, // Assign controller
          children: const [
            AllEntriesView(), 
            CategoriesView(), 
          ],
        ),
        // --- DYNAMIC FAB LOGIC ---
        floatingActionButton: _currentIndex == 0 
          ? FloatingActionButton( // Show Add Entry FAB for Tab 0
              key: const ValueKey('add_entry_fab'), // Optional key
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEntryScreen(),
                    fullscreenDialog: true,
                  ),
                );
              },
              backgroundColor: Colors.blueAccent,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : FloatingActionButton( // Show Add Category FAB for Tab 1
              key: const ValueKey('add_category_fab'), // Optional key
              onPressed: () => _showAddCategoryDialog(context, ref),
              backgroundColor: Colors.tealAccent,
              child: const Icon(Icons.create_new_folder_outlined, color: Colors.black87), // Changed icon
            ),
        // --- END DYNAMIC FAB LOGIC ---
      );
  }
}