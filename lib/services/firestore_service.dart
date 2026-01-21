import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore Service for Real-Time Data Management
/// Demonstrates CRUD operations with real-time synchronization
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Collection reference for tasks
  CollectionReference get tasksCollection => _firestore.collection('tasks');

  /// Add a new task
  /// Returns the document ID of the newly created task
  Future<String> addTask(String title, String userId) async {
    final docRef = await tasksCollection.add({
      'title': title,
      'userId': userId,
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Get tasks as a real-time stream
  /// This automatically updates when data changes in Firestore
  Stream<QuerySnapshot> getTasks(String userId) {
    return tasksCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get all tasks (for demonstration of real-time sync across users)
  Stream<QuerySnapshot> getAllTasks() {
    return tasksCollection
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  /// Update task completion status
  Future<void> toggleTaskCompletion(String taskId, bool completed) async {
    await tasksCollection.doc(taskId).update({
      'completed': !completed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update task title
  Future<void> updateTaskTitle(String taskId, String newTitle) async {
    await tasksCollection.doc(taskId).update({
      'title': newTitle,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    await tasksCollection.doc(taskId).delete();
  }

  /// Batch write example - Add multiple tasks at once
  Future<void> addMultipleTasks(List<String> titles, String userId) async {
    final batch = _firestore.batch();

    for (final title in titles) {
      final docRef = tasksCollection.doc();
      batch.set(docRef, {
        'title': title,
        'userId': userId,
        'completed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  /// Listen to a specific task
  Stream<DocumentSnapshot> getTask(String taskId) {
    return tasksCollection.doc(taskId).snapshots();
  }
}
