import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../data/student_directory_repository.dart';

class StudentDirectoryScreen extends StatefulWidget {
  const StudentDirectoryScreen({super.key});

  @override
  State<StudentDirectoryScreen> createState() => _StudentDirectoryScreenState();
}

class _StudentDirectoryScreenState extends State<StudentDirectoryScreen> {
  final StudentDirectoryRepository _repository = StudentDirectoryRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approved Student Directory'),
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editEntry(),
        backgroundColor: AppColors.amaMaroon,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add student'),
      ),
      body: StreamBuilder<List<StudentDirectoryEntry>>(
        stream: _repository.watchEntries(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _DirectoryMessage(
              message: 'Could not load directory: ${snapshot.error}',
              icon: Icons.error_outline,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            return const _DirectoryMessage(
              message: 'No students have been approved yet.',
              icon: Icons.groups_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: entry.active
                        ? AppColors.amaMaroonLight
                        : Colors.grey.shade200,
                    child: Icon(
                      Icons.school_outlined,
                      color: entry.active ? AppColors.amaMaroon : Colors.grey,
                    ),
                  ),
                  title: Text(entry.usn),
                  subtitle: Text(entry.email),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await _editEntry(entry: entry);
                      } else if (action == 'toggle') {
                        await _save(
                          usn: entry.usn,
                          email: entry.email,
                          active: !entry.active,
                        );
                      } else if (action == 'delete') {
                        await _confirmDelete(entry);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit email'),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(entry.active ? 'Deactivate' : 'Reactivate'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          entry.active
                              ? Icons.check_circle
                              : Icons.pause_circle,
                          color: entry.active ? Colors.green : Colors.grey,
                        ),
                        Text(
                          entry.active ? 'Active' : 'Inactive',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _editEntry({StudentDirectoryEntry? entry}) async {
    final usnController = TextEditingController(text: entry?.usn ?? '');
    final emailController = TextEditingController(text: entry?.email ?? '');
    final formKey = GlobalKey<FormState>();
    var active = entry?.active ?? true;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            entry == null ? 'Approve student' : 'Edit directory entry',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: usnController,
                  enabled: entry == null,
                  keyboardType: TextInputType.number,
                  maxLength: 11,
                  decoration: const InputDecoration(labelText: '11-digit USN'),
                  validator: (value) =>
                      value == null ||
                          !RegExp(r'^\d{11}$').hasMatch(value.trim())
                      ? 'Enter an 11-digit USN'
                      : null,
                ),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Student email'),
                  validator: (value) =>
                      value == null ||
                          !RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value.trim())
                      ? 'Enter a valid email'
                      : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Approved for registration'),
                  value: active,
                  onChanged: (value) => setDialogState(() => active = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result == true && mounted) {
      await _save(
        usn: usnController.text,
        email: emailController.text,
        active: active,
        isNew: entry == null,
      );
    }
    usnController.dispose();
    emailController.dispose();
  }

  Future<void> _confirmDelete(StudentDirectoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete directory entry?'),
        content: Text('This removes approval for USN ${entry.usn}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await _repository.deleteEntry(entry.usn);
      } on FirebaseException catch (error) {
        _showError(error.message ?? 'Could not delete the directory entry.');
      }
    }
  }

  Future<void> _save({
    required String usn,
    required String email,
    required bool active,
    bool isNew = false,
  }) async {
    try {
      await _repository.saveEntry(
        usn: usn,
        email: email,
        active: active,
        isNew: isNew,
      );
    } on StateError catch (error) {
      _showError(error.message);
    } on FirebaseException catch (error) {
      _showError(error.message ?? 'Could not save the directory entry.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade800),
    );
  }
}

class _DirectoryMessage extends StatelessWidget {
  const _DirectoryMessage({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.grey),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
