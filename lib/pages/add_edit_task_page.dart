// lib/pages/add_edit_task_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddEditTaskPage extends StatefulWidget {
  final QueryDocumentSnapshot? taskDoc; // jika null -> create

  // Menambahkan key ke konstruktor dan meneruskan ke super
  const AddEditTaskPage({super.key, this.taskDoc}); 

  @override
  // ignore: library_private_types_in_public_api
  _AddEditTaskPageState createState() => _AddEditTaskPageState();
}


class _AddEditTaskPageState extends State<AddEditTaskPage> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    if (widget.taskDoc != null) {
      _isEdit = true;
      final data = widget.taskDoc!.data() as Map<String, dynamic>;
      _titleCtrl.text = data['title'] ?? '';
      _categoryCtrl.text = data['category'] ?? '';
      _descCtrl.text = data['description'] ?? '';
      if (data['dueDate'] != null) _dueDate = (data['dueDate'] as Timestamp).toDate();
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _dueDate ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() => _dueDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _dueTime ?? TimeOfDay.now());
    if (t != null) setState(() => _dueTime = t);
  }

  Future<void> _save() async {
  if (_titleCtrl.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Judul wajib diisi')));
    return;
  }
  final user = FirebaseAuth.instance.currentUser!;
  final Map<String, dynamic> data = {
    'uid': user.uid,
    'title': _titleCtrl.text.trim(),
    'category': _categoryCtrl.text.trim().isEmpty ? 'Other' : _categoryCtrl.text.trim(),
    'description': _descCtrl.text.trim(),
    'dueDate': _dueDate == null ? null : Timestamp.fromDate(_combineDateTime(_dueDate!, _dueTime)),
    'completed': widget.taskDoc != null ? (widget.taskDoc!['completed'] ?? false) : false,
    'createdAt': FieldValue.serverTimestamp(),
  };

  if (_isEdit) {
    await widget.taskDoc!.reference.update(data);
  } else {
    await FirebaseFirestore.instance.collection('tasks').add(data);
  }

  // Periksa apakah widget masih mounted sebelum memanggil Navigator
  if (mounted) {
    Navigator.pop(context);
  }
}


  DateTime _combineDateTime(DateTime date, TimeOfDay? time) {
    if (time == null) return DateTime(date.year, date.month, date.day);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Task' : 'Tambah Task')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: 'Judul')),
            SizedBox(height: 10),
            TextField(controller: _categoryCtrl, decoration: InputDecoration(labelText: 'Kategori')),
            SizedBox(height: 10),
            TextField(controller: _descCtrl, decoration: InputDecoration(labelText: 'Deskripsi'), maxLines: 4),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_dueDate == null ? 'Belum pilih tanggal' : 'Tanggal: ${_dueDate!.toLocal().toString().split(' ')[0]}'),
                ElevatedButton(onPressed: _pickDate, child: Text('Pilih Tanggal')),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_dueTime == null ? 'Belum pilih waktu' : 'Waktu: ${_dueTime!.format(context)}'),
                ElevatedButton(onPressed: _pickTime, child: Text('Pilih Waktu')),
              ],
            ),
            SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _save, child: Text(_isEdit ? 'Simpan' : 'Tambah'))),
          ],
        ),
      ),
    );
  }
}
