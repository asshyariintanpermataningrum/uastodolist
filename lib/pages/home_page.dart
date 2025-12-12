// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'add_edit_task_page.dart';
import '../services/auth_service.dart';
import '../pages/profile_page.dart'; // route helper

class HomePage extends StatefulWidget {
  const HomePage({super.key});  // Menambahkan parameter key

  @override
  // ignore: library_private_types_in_public_api
  _HomePageState createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {
  String filter = 'all';
  final List<String> preset = ['all', 'complete', 'Work', 'Study', 'Home', 'Other'];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final tasksQuery = FirebaseFirestore.instance
        .collection('tasks')
        .where('uid', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: Text('My ToDo'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage())),
          ),
          IconButton(icon: Icon(Icons.logout), onPressed: () async => await AuthService().signOut()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditTaskPage())),
      ),
      body: Column(
        children: [
          SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: preset.map((p) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ChoiceChip(
                  label: Text(p),
                  selected: filter == p,
                  onSelected: (_) => setState(() => filter = p),
                ),
              )).toList(),
            ),
          ),
          Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: tasksQuery.snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
                if (!snap.hasData || snap.data!.docs.isEmpty) return Center(child: Text('Belum ada tugas'));

                final docs = snap.data!.docs.where((d) {
                  final completed = d['completed'] ?? false;
                  final category = d['category'] ?? '';
                  if (filter == 'all') return true;
                  if (filter == 'complete') return completed == true;
                  return category == filter;
                }).toList();

                if (docs.isEmpty) return Center(child: Text('Tidak ada tugas untuk filter ini'));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    return Card(
                      child: ListTile(
                        title: Text(doc['title'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kategori: ${doc['category'] ?? '-'}'),
                            if (doc['dueDate'] != null)
                              Text('Due: ${(doc['dueDate'] as Timestamp).toDate()}'),
                          ],
                        ),
                        leading: IconButton(
                          icon: Icon(doc['completed'] == true ? Icons.check_box : Icons.check_box_outline_blank),
                          onPressed: () async {
                            await doc.reference.update({'completed': !(doc['completed'] ?? false)});
                          },
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: Icon(Icons.edit), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditTaskPage(taskDoc: doc)))),
                            IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () async => await doc.reference.delete()),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
