// lib/models/task.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  String id;
  String uid;
  String title;
  String category;
  String description;
  DateTime? dueDate;
  bool completed;

  TaskModel({
    this.id = '',
    required this.uid,
    required this.title,
    this.category = 'Other',
    this.description = '',
    this.dueDate,
    this.completed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'title': title,
      'category': category,
      'description': description,
      'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate!),
      'completed': completed,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory TaskModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      title: data['title'] ?? '',
      category: data['category'] ?? 'Other',
      description: data['description'] ?? '',
      dueDate: data['dueDate'] != null ? (data['dueDate'] as Timestamp).toDate() : null,
      completed: data['completed'] ?? false,
    );
  }
}
