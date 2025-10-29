import 'package:cipher/controllers/vault_controller.dart';
import 'package:cipher/models/category.dart'; // <-- Add Import
import 'package:cipher/models/entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditEntryScreen extends ConsumerStatefulWidget {
  final Entry entry; // The entry we are editing

  const EditEntryScreen({super.key, required this.entry});

  @override
  ConsumerState<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends ConsumerState<EditEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _urlController;
  late TextEditingController _notesController;
  
  dynamic _selectedCategoryKey; // <-- State for selected category
  
  bool _isLoading = false;
  bool _isPasswordDecrypted = false; 

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry.title);
    _usernameController = TextEditingController(text: widget.entry.username);
    _passwordController = TextEditingController(); 
    _urlController = TextEditingController(text: widget.entry.url);
    _notesController = TextEditingController(text: widget.entry.notes);
    _selectedCategoryKey = widget.entry.categoryKey; // <-- Initialize category
  }

  @override
  void dispose() {
    // ... dispose controllers unchanged ...
    _titleController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _decryptAndShowPassword() async {
     // ... unchanged ...
     setState(() { _isLoading = true; });
     try {
       final decrypted = await ref.read(vaultControllerProvider).decryptPassword(widget.entry);
       _passwordController.text = decrypted;
       _isPasswordDecrypted = true;
     } catch(e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to decrypt password: $e')),
        );
     } finally {
        if(mounted) setState(() { _isLoading = false; });
     }
  }


  Future<void> _saveEntry() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text.isEmpty && !_isPasswordDecrypted) {
         ScaffoldMessenger.of(context).showSnackBar( /* ... unchanged ... */ 
          const SnackBar(content: Text('Please reveal and confirm the password before saving.')),
        );
        return;
      }
      
      setState(() { _isLoading = true; });

      try {
        await ref.read(vaultControllerProvider).updateEntry(
          existingEntry: widget.entry, 
          title: _titleController.text,
          username: _usernameController.text,
          password: _passwordController.text, 
          categoryKey: _selectedCategoryKey, // <-- Pass updated key
          url: _urlController.text,
          notes: _notesController.text,
        );
        
        if (mounted) {
          Navigator.pop(context); 
          Navigator.pop(context); 
        }
      } catch (e) {
        setState(() { _isLoading = false; });
        ScaffoldMessenger.of(context).showSnackBar( /* ... unchanged ... */ 
          SnackBar(content: Text('Failed to save entry: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch categories for dropdown
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar( /* ... unchanged ... */ 
        title: const Text('Edit Entry'),
        actions: [
          _isLoading 
            ? const Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            : IconButton(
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
                 // Show dots initially, reveal plaintext on demand
                obscureText: !_isPasswordDecrypted,
                decoration: InputDecoration(
                  labelText: 'Password',
                  // Add a button to reveal the password
                  suffixIcon: IconButton(
                    icon: Icon(_isPasswordDecrypted ? Icons.visibility_off : Icons.visibility),
                    onPressed: _isPasswordDecrypted ? null : _decryptAndShowPassword, 
                  ),
                ),
                validator: (val) {
                  // Only require if it's been revealed (meaning user intends to change it)
                  // or if it was empty to begin with (shouldn't happen but safe check)
                  if (_isPasswordDecrypted && (val == null || val.isEmpty)) {
                     return 'Required field';
                  }
                  return null;
                }
              ),
              const SizedBox(height: 16),
              // --- Category Dropdown (NEW) ---
              categoriesAsync.when(
                 data: (categories) => DropdownButtonFormField<dynamic>(
                    // Set initial value from state
                    value: _selectedCategoryKey, 
                    decoration: const InputDecoration(labelText: 'Category (optional)'),
                    items: [
                      const DropdownMenuItem<dynamic>(
                        value: null, 
                        child: Text('None'),
                      ),
                      ...categories.map((Category cat) {
                        return DropdownMenuItem<dynamic>(
                          value: cat.key,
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