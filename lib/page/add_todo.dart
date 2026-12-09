import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../util/rounded_button.dart';
import '../util/todo_form_helper.dart';

/// Halaman untuk MENAMBAH (Create) data To-Do baru ke koleksi `todo` di Firestore.
class AddTodo extends StatefulWidget {
  const AddTodo({super.key});

  @override
  State<AddTodo> createState() => _AddTodoState();
}

class _AddTodoState extends State<AddTodo> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _createController = TextEditingController(
    text: formatDate(DateTime.now()), // Date Create otomatis diisi hari ini
  );
  final _dueController = TextEditingController();

  String _priority = 'Medium';
  bool _isSaving = false;

  @override
  void dispose() {
    _descController.dispose();
    _createController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  /// Membuka kalender untuk [controller], lalu menaruh hasilnya sebagai teks.
  Future<void> _selectDate(TextEditingController controller) async {
    final initial = parseDate(controller.text) ?? DateTime.now();
    final picked = await pickDate(context, initial);
    if (picked != null) {
      setState(() => controller.text = formatDate(picked));
    }
  }

  /// Validasi form lalu simpan dokumen baru ke Firestore.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isSaving = true);
    try {
      // add() membuat dokumen baru dengan ID acak di koleksi `todo`.
      await FirebaseFirestore.instance.collection('todo').add({
        'desc_task': _descController.text.trim(),
        'date_create': _createController.text,
        'due_date': _dueController.text,
        'priority': _priority,
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('To-Do berhasil disimpan ke Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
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
        title: const Text('Add To-Do', style: TextStyle(color: Colors.white)),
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
                        title: 'Save To-Do',
                        onPressed: _save,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
