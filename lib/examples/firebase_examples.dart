// Example Usage Demonstrations for Firebase Services

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

// ============================================================================
// FIREBASE AUTHENTICATION EXAMPLES
// ============================================================================

/// Example 1: Sign Up with Email/Password
Future<void> exampleSignUp() async {
  try {
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: 'user@example.com',
      password: 'SecurePass123',
    );
    print('User created: ${credential.user?.uid}');
  } on FirebaseAuthException catch (e) {
    if (e.code == 'weak-password') {
      print('The password provided is too weak.');
    } else if (e.code == 'email-already-in-use') {
      print('An account already exists for that email.');
    }
  }
}

/// Example 2: Sign In
Future<void> exampleSignIn() async {
  try {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: 'user@example.com',
      password: 'SecurePass123',
    );
    print('User signed in: ${credential.user?.email}');
  } catch (e) {
    print('Sign in failed: $e');
  }
}

/// Example 3: Check Current User
void exampleCheckUser() {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    print('User is logged in: ${user.email}');
  } else {
    print('No user logged in');
  }
}

/// Example 4: Sign Out
Future<void> exampleSignOut() async {
  await FirebaseAuth.instance.signOut();
  print('User signed out');
}

/// Example 5: Listen to Auth State Changes
void exampleAuthStateListener() {
  FirebaseAuth.instance.authStateChanges().listen((User? user) {
    if (user == null) {
      print('User is currently signed out!');
    } else {
      print('User is signed in: ${user.email}');
    }
  });
}

// ============================================================================
// CLOUD FIRESTORE EXAMPLES
// ============================================================================

/// Example 6: Add a Document
Future<void> exampleAddDocument() async {
  final collection = FirebaseFirestore.instance.collection('tasks');
  
  final docRef = await collection.add({
    'title': 'Learn Firebase',
    'completed': false,
    'createdAt': FieldValue.serverTimestamp(),
    'userId': FirebaseAuth.instance.currentUser?.uid,
  });
  
  print('Document added with ID: ${docRef.id}');
}

/// Example 7: Get Documents (One-time read)
Future<void> exampleGetDocuments() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('tasks')
      .where('completed', isEqualTo: false)
      .get();
  
  for (var doc in snapshot.docs) {
    print('${doc.id} => ${doc.data()}');
  }
}

/// Example 8: Real-Time Listener (StreamBuilder in UI)
void exampleRealtimeListener() {
  FirebaseFirestore.instance
      .collection('tasks')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .listen((snapshot) {
    print('Received ${snapshot.docs.length} documents');
    
    for (var change in snapshot.docChanges) {
      if (change.type == DocumentChangeType.added) {
        print('New task: ${change.doc.data()}');
      } else if (change.type == DocumentChangeType.modified) {
        print('Modified task: ${change.doc.data()}');
      } else if (change.type == DocumentChangeType.removed) {
        print('Removed task: ${change.doc.id}');
      }
    }
  });
}

/// Example 9: Update a Document
Future<void> exampleUpdateDocument(String docId) async {
  await FirebaseFirestore.instance
      .collection('tasks')
      .doc(docId)
      .update({
    'completed': true,
    'updatedAt': FieldValue.serverTimestamp(),
  });
  
  print('Document updated');
}

/// Example 10: Delete a Document
Future<void> exampleDeleteDocument(String docId) async {
  await FirebaseFirestore.instance
      .collection('tasks')
      .doc(docId)
      .delete();
  
  print('Document deleted');
}

/// Example 11: Batch Write (Multiple operations at once)
Future<void> exampleBatchWrite() async {
  final batch = FirebaseFirestore.instance.batch();
  final collection = FirebaseFirestore.instance.collection('tasks');
  
  // Add multiple documents
  for (int i = 0; i < 5; i++) {
    final docRef = collection.doc();
    batch.set(docRef, {
      'title': 'Task $i',
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  
  await batch.commit();
  print('Batch write completed');
}

/// Example 12: Transaction (Atomic operations)
Future<void> exampleTransaction(String docId) async {
  final docRef = FirebaseFirestore.instance.collection('counters').doc(docId);
  
  await FirebaseFirestore.instance.runTransaction((transaction) async {
    final snapshot = await transaction.get(docRef);
    
    if (!snapshot.exists) {
      transaction.set(docRef, {'count': 1});
    } else {
      final newCount = (snapshot.data()?['count'] ?? 0) + 1;
      transaction.update(docRef, {'count': newCount});
    }
  });
  
  print('Transaction completed');
}

// ============================================================================
// FIREBASE STORAGE EXAMPLES
// ============================================================================

/// Example 13: Upload a File
Future<String> exampleUploadFile(File file) async {
  final storageRef = FirebaseStorage.instance.ref();
  final fileRef = storageRef.child('uploads/${DateTime.now().millisecondsSinceEpoch}.jpg');
  
  try {
    await fileRef.putFile(file);
    final downloadUrl = await fileRef.getDownloadURL();
    print('File uploaded: $downloadUrl');
    return downloadUrl;
  } catch (e) {
    print('Upload failed: $e');
    rethrow;
  }
}

/// Example 14: Upload with Progress Tracking
void exampleUploadWithProgress(File file) {
  final storageRef = FirebaseStorage.instance.ref();
  final fileRef = storageRef.child('uploads/${file.path.split('/').last}');
  final uploadTask = fileRef.putFile(file);
  
  uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
    final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
    print('Upload progress: ${progress.toStringAsFixed(2)}%');
  });
}

/// Example 15: Download URL
Future<String> exampleGetDownloadUrl(String path) async {
  final ref = FirebaseStorage.instance.ref(path);
  final url = await ref.getDownloadURL();
  print('Download URL: $url');
  return url;
}

/// Example 16: Delete a File
Future<void> exampleDeleteFile(String path) async {
  try {
    final ref = FirebaseStorage.instance.ref(path);
    await ref.delete();
    print('File deleted');
  } catch (e) {
    print('Delete failed: $e');
  }
}

/// Example 17: List Files in a Directory
Future<void> exampleListFiles() async {
  final storageRef = FirebaseStorage.instance.ref('uploads/');
  final listResult = await storageRef.listAll();
  
  print('Found ${listResult.items.length} files:');
  for (var item in listResult.items) {
    print('- ${item.name}');
  }
}

// ============================================================================
// ADVANCED PATTERNS
// ============================================================================

/// Example 18: Compound Queries
Future<void> exampleCompoundQuery() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('tasks')
      .where('userId', isEqualTo: 'user123')
      .where('completed', isEqualTo: false)
      .orderBy('createdAt', descending: true)
      .limit(10)
      .get();
  
  print('Found ${snapshot.docs.length} incomplete tasks');
}

/// Example 19: Subcollections
Future<void> exampleSubcollections() async {
  final userDoc = FirebaseFirestore.instance.collection('users').doc('user123');
  
  // Add to subcollection
  await userDoc.collection('notifications').add({
    'message': 'Welcome!',
    'read': false,
    'createdAt': FieldValue.serverTimestamp(),
  });
  
  // Query subcollection
  final notifications = await userDoc.collection('notifications')
      .where('read', isEqualTo: false)
      .get();
  
  print('${notifications.docs.length} unread notifications');
}

/// Example 20: Error Handling Best Practices
Future<void> exampleErrorHandling() async {
  try {
    // Firebase operation
    await FirebaseFirestore.instance.collection('tasks').add({
      'title': 'Test Task',
    });
  } on FirebaseException catch (e) {
    // Handle Firebase-specific errors
    print('Firebase Error: ${e.code} - ${e.message}');
  } catch (e) {
    // Handle other errors
    print('Unknown error: $e');
  }
}

// ============================================================================
// REAL-TIME SYNC DEMONSTRATION
// ============================================================================

/// Example 21: Demonstrate Real-Time Sync
/// This shows how data updates automatically across devices
void demonstrateRealtimeSync() {
  print('=== Real-Time Sync Demo ===');
  print('1. Run this app on two devices');
  print('2. Sign in with the same account');
  print('3. Add a task on Device 1');
  print('4. Watch it appear instantly on Device 2!');
  print('5. Edit on Device 2');
  print('6. Watch Device 1 update automatically!');
  print('');
  print('The magic: StreamBuilder + Firestore .snapshots()');
  print('No manual refresh needed! 🔥');
}

// ============================================================================
// MAIN FUNCTION FOR TESTING
// ============================================================================

void main() async {
  // Initialize Firebase first
  // await Firebase.initializeApp();
  
  print('Firebase Examples Ready!');
  print('Copy any example function into your code to use it.');
  print('');
  demonstrateRealtimeSync();
}
