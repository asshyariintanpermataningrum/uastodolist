// lib/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<int> _completedCount(String uid) async {
    final snap = await FirebaseFirestore.instance.collection('tasks').where('uid', isEqualTo: uid).where('completed', isEqualTo: true).get();
    return snap.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 32, child: Text(user.displayName != null && user.displayName!.isNotEmpty ? user.displayName![0] : 'U')),
            SizedBox(height: 12),
            Text('Nama: ${user.displayName ?? '-'}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 6),
            Text('Email: ${user.email ?? '-'}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            FutureBuilder<int>(
              future: _completedCount(user.uid),
              builder: (context, snap) {
                if (!snap.hasData) return CircularProgressIndicator();
                return Text('Task selesai: ${snap.data}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
              },
            ),
            SizedBox(height: 24),
            ElevatedButton(onPressed: () async => await AuthService().signOut(), child: Text('Sign Out')),
          ],
        ),
      ),
    );
  }
}

// route helper so main.dart can reference ProfilePage without import cycles
class ProfilePageRoute extends StatelessWidget {
  const ProfilePageRoute({super.key});
  @override
  Widget build(BuildContext context) => ProfilePage();
}
