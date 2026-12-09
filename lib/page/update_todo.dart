import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../util/rounded_button.dart';
import '../util/todo_form_helper.dart';

/// Halaman untuk MENGUBAH (Update) data To-Do yang sudah ada di Firestore.
/// Data awal dikirim dari ItemCard lewat `arguments` pada Navigator.
class UpdateTodo extends StatefulWidget {
  const UpdateTodo({super.key});

  @override
  State<UpdateTodo> createState() => _UpdateTodoState();
}

class _UpdateTodoState extends State<UpdateTodo> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _createController = TextEditingController();
  final _dueController = TextEditingController();

  String _documentId = '';
  String _priority = 'Medium';
  bool _isSaving = false;
  bool _initialized = false; // supaya argumen hanya dibaca satu kali

  /// Argumen route baru tersedia di sini (bukan di initState), jadi dibaca di sini.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _documentId = '${args['documentId'] ?? ''}';
      _descController.text = '${args['desc_task'] ?? ''}';
      _createController.text = '${args['date_create'] ?? ''}';
      _dueController.text = '${args['due_date'] ?? ''}';
      final p = '${args['priority'] ?? ''}';
      _priority = kPriorities.contains(p) ? p : 'Medium';
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _createController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final initial = parseDate(controller.text) ?? DateTime.now();
    final picked = await pickDate(context, initial);
    if (picked != null) {
      setState(() => controller.text = formatDate(picked));
    }
  }

  /// Validasi form lalu perbarui dokumen yang ID-nya sama di Firestore.
  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isSaving = true);
    try {
      // update() hanya mengubah field yang dikirim pada dokumen dengan ID ini.
      await FirebaseFirestore.instance
          .collection('todo')
          .doc(_documentId)
          .update({
        'desc_task': _descController.text.trim(),
        'date_create': _createController.text,
        'due_date': _dueController.text,
        'priority': _priority,
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('To-Do berhasil diperbarui di Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title:
            const Text('Update To-Do', style: TextStyle(color: Colors.white)),
        backgroundColor: kTodoPurple,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _descController,
                  decoration: todoFieldDecoration(
                    label: 'Task Description',
                    icon: Icons.check_circle_outline,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Deskripsi tugas wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _createController,
                  readOnly: true,
                  onTap: () => _selectDate(_createController),
                  decoration: todoFieldDecoration(
                    label: 'Date Create',
                    icon: Icons.calendar_today,
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Date create wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dueController,
                  readOnly: true,
                  onTap: () => _selectDate(_dueController),
                  decoration: todoFieldDecoration(
                    label: 'Due Date',
                    icon: Icons.calendar_today,
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Due date wajib diisi';
                    final due = parseDate(v);
                    final created = parseDate(_createController.text);
                    if (due != null && created != null && due.isBefore(created)) {
                      return 'Due date tidak boleh sebelum Date Create';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _priority,
                  decoration: todoFieldDecoration(
                    label: 'Priority',
                    icon: Icons.flag,
                  ),
                  items: kPriorities
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _priority = v);
                  },
                ),
                const SizedBox(height: 24),
                _isSaving
                    ? const CircularProgressIndicator(color: kTodoPurple)
                    : RoundedButton(
                        colour: kTodoPurple,
                        title: 'Update To-Do',
                        onPressed: _update,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
