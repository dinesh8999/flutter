# Firebase Quick Reference Guide

## 🚀 Essential Commands

### Project Setup
```bash
# Install dependencies
flutter pub get

# Check Flutter installation
flutter doctor

# List available devices
flutter devices

# Run app
flutter run

# Run on specific device
flutter run -d chrome
flutter run -d emulator-5554

# Hot reload (in running app)
r

# Hot restart (in running app)
R

# Clean build
flutter clean
flutter pub get
flutter run
```

### FlutterFire CLI (Optional)
```bash
# Install
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure

# Update configuration
flutterfire configure --force
```

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry, Firebase init
├── services/
│   ├── firebase_auth_service.dart      # Authentication
│   ├── firestore_service.dart          # Database
│   └── firebase_storage_service.dart   # File storage
├── screens/
│   ├── auth_screen.dart         # Login/signup UI
│   └── tasks_screen.dart        # Main app UI
└── examples/
    └── firebase_examples.dart   # Code snippets
```

## 🔥 Firebase Services Quick Reference

### Authentication
```dart
// Current user
FirebaseAuth.instance.currentUser

// Sign up
await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: email,
  password: password,
);

// Sign in
await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: email,
  password: password,
);

// Sign out
await FirebaseAuth.instance.signOut();

// Auth state listener
FirebaseAuth.instance.authStateChanges().listen((user) {
  if (user != null) print('Logged in');
});
```

### Firestore Database
```dart
// Reference
final db = FirebaseFirestore.instance;

// Add document
await db.collection('tasks').add({
  'title': 'Task title',
  'completed': false,
  'createdAt': FieldValue.serverTimestamp(),
});

// Get documents (one-time)
final snapshot = await db.collection('tasks').get();

// Real-time listener (the magic!)
db.collection('tasks')
  .orderBy('createdAt')
  .snapshots()
  .listen((snapshot) {
    // Auto-updates when data changes!
  });

// Update document
await db.collection('tasks').doc(id).update({
  'completed': true,
});

// Delete document
await db.collection('tasks').doc(id).delete();

// Query with filters
db.collection('tasks')
  .where('completed', isEqualTo: false)
  .where('userId', isEqualTo: uid)
  .orderBy('createdAt', descending: true)
  .limit(10)
  .snapshots();
```

### Firebase Storage
```dart
// Reference
final storage = FirebaseStorage.instance;

// Upload file
final ref = storage.ref().child('path/to/file.jpg');
await ref.putFile(file);

// Get download URL
final url = await ref.getDownloadURL();

// Delete file
await ref.delete();

// Upload with progress
final uploadTask = ref.putFile(file);
uploadTask.snapshotEvents.listen((snapshot) {
  final progress = snapshot.bytesTransferred / snapshot.totalBytes;
  print('Progress: ${progress * 100}%');
});
```

## 🎯 Common Patterns

### StreamBuilder for Real-Time UI
```dart
StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('tasks')
      .snapshots(),
  builder: (context, snapshot) {
    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    }
    
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator();
    }
    
    final docs = snapshot.data!.docs;
    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        return ListTile(
          title: Text(data['title']),
        );
      },
    );
  },
)
```

### FutureBuilder for One-Time Data
```dart
FutureBuilder<DocumentSnapshot>(
  future: FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .get(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final data = snapshot.data!.data() as Map<String, dynamic>;
      return Text(data['name']);
    }
    return CircularProgressIndicator();
  },
)
```

### Error Handling
```dart
try {
  await someFirebaseOperation();
} on FirebaseAuthException catch (e) {
  // Handle auth errors
  print('Auth error: ${e.code} - ${e.message}');
} on FirebaseException catch (e) {
  // Handle other Firebase errors
  print('Firebase error: ${e.code} - ${e.message}');
} catch (e) {
  // Handle other errors
  print('Error: $e');
}
```

## 🔒 Security Rules

### Firestore (Development)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      // Allow authenticated users only
      allow read, write: if request.auth != null;
    }
  }
}
```

### Firestore (Production)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /tasks/{taskId} {
      // Users can only access their own tasks
      allow read, write: if request.auth != null && 
                           request.auth.uid == resource.data.userId;
    }
  }
}
```

### Storage (Development)
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 🐛 Common Issues & Fixes

| Issue | Solution |
|-------|----------|
| "Default FirebaseApp is not initialized" | Add `await Firebase.initializeApp()` in `main()` |
| "PERMISSION_DENIED" | Check Firestore security rules |
| "MissingPluginException" | Run `flutter clean && flutter pub get` |
| Real-time not working | Use `.snapshots()` not `.get()` |
| Can't sign up | Enable Email/Password in Firebase Console |
| Build failed | Check `google-services.json` is in `android/app/` |

## 📊 Firebase Console URLs

- **Project Dashboard**: `https://console.firebase.google.com/project/YOUR_PROJECT`
- **Authentication**: `https://console.firebase.google.com/project/YOUR_PROJECT/authentication`
- **Firestore**: `https://console.firebase.google.com/project/YOUR_PROJECT/firestore`
- **Storage**: `https://console.firebase.google.com/project/YOUR_PROJECT/storage`

## 💡 Pro Tips

1. **Use StreamBuilder** for real-time data (not FutureBuilder)
2. **Always await** Firebase operations in try-catch blocks
3. **Use FieldValue.serverTimestamp()** for consistent timestamps
4. **Index your queries** for better performance (Firebase tells you in console)
5. **Test security rules** before deploying to production
6. **Enable offline persistence** for better UX:
   ```dart
   FirebaseFirestore.instance.settings = Settings(
     persistenceEnabled: true,
   );
   ```
7. **Use batch writes** for multiple operations:
   ```dart
   final batch = FirebaseFirestore.instance.batch();
   // Add operations to batch
   await batch.commit();
   ```

## 📱 Testing Real-Time Sync

### Single Device Test
1. Run app
2. Add data in app
3. Open Firebase Console
4. Watch data appear
5. Edit in console
6. Watch app update!

### Multi-Device Test
```bash
# Terminal 1
flutter run -d chrome

# Terminal 2
flutter run

# Now test sync between both!
```

## 🎓 Learning Path

1. ✅ Complete Firebase setup
2. ✅ Test authentication
3. ✅ Add/read/update/delete data
4. ✅ Test real-time sync
5. ✅ Test multi-device sync
6. 📹 Record demo video
7. 📄 Document your learning
8. 🚀 Deploy to production!

## 📚 Documentation Links

- **Firebase Docs**: https://firebase.google.com/docs
- **FlutterFire**: https://firebase.flutter.dev/
- **Firestore Guide**: https://firebase.google.com/docs/firestore
- **Auth Guide**: https://firebase.google.com/docs/auth
- **Storage Guide**: https://firebase.google.com/docs/storage

## 🎯 Key Takeaways

✨ **Firebase is Backend-as-a-Service**: No servers to manage!

🔥 **Real-Time Sync is Automatic**: Use `.snapshots()` with StreamBuilder

🔐 **Security Rules Matter**: Always set proper rules before production

📱 **Offline Support Built-in**: Firebase caches data automatically

⚡ **Scales Automatically**: From 10 to 10M users without code changes

---

**Happy Coding with Firebase!** 🚀
