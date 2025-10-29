import 'package:cipher/controllers/vault_controller.dart';
import 'package:cipher/models/category.dart'; // <-- Add Import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddEntryScreen extends ConsumerStatefulWidget {
  const AddEntryScreen({super.key});

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _urlController = TextEditingController();
  final _notesController = TextEditingController();
  
  dynamic _selectedCategoryKey; // <-- State for selected category
  
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });

      try {
        await ref.read(vaultControllerProvider).addEntry(
          title: _titleController.text,
          username: _usernameController.text,
          password: _passwordController.text,
          categoryKey: _selectedCategoryKey, // <-- Pass the key
          url: _urlController.text,
          notes: _notesController.text,
        );
        
        if (mounted) {
          Navigator.pop(context); // Go back to the home screen
        }
      } catch (e) {
        setState(() { _isLoading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save entry: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch categories for the dropdown
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Entry'),
        actions: [
          _isLoading 
            ? const Padding( /* ... spinner code unchanged ... */ 
                padding: EdgeInsets.all(16.0),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            : IconButton( /* ... save icon unchanged ... */ 
                icon: const Icon(Icons.save),
                onPressed: _saveEntry,
              ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField( /* ... title unchanged ... */ 
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              TextFormField( /* ... username unchanged ... */ 
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username/Email'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              TextFormField( /* ... password unchanged ... */ 
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (val) => (val == null || val.isEmpty) ? 'Required field' : null,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              // --- Category Dropdown (NEW) ---
              categoriesAsync.when(
                 data: (categories) => DropdownButtonFormField<dynamic>(
                    value: _selectedCategoryKey,
                    decoration: const InputDecoration(labelText: 'Category (optional)'),
                    items: [
                       // Add a "None" option explicitly
                      const DropdownMenuItem<dynamic>(
                        value: null, 
                        child: Text('None'),
                      ),
                      // Map categories to dropdown items
                      ...categories.map((Category cat) {
                        return DropdownMenuItem<dynamic>(
                          value: cat.key, // Use Hive key as the value
                          child: Text(cat.name),
                        );
                      }).toList(),
                    ],
                    onChanged: (dynamic newValue) {
                      setState(() {
                        _selectedCategoryKey = newValue;
                      });
                    },
                  ),
                 loading: () => const Center(child: CircularProgressIndicator()),
                 error: (e, s) => Text('Error loading categories: $e'),
              ),
              // --- END Category Dropdown ---
              const SizedBox(height: 16),
              TextFormField( /* ... url unchanged ... */ 
                controller: _urlController,
                decoration: const InputDecoration(labelText: 'URL (optional)'),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              TextFormField( /* ... notes unchanged ... */ 
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}