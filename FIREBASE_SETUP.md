# Firebase Setup Guide

## Quick Start Steps

### 1. Install Dependencies
Run in your project directory:
```bash
flutter pub get
```

### 2. Configure Firebase

#### Option A: Using FlutterFire CLI (Recommended)
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your project
flutterfire configure
```

This will:
- Create a Firebase project (or use existing)
- Register your Flutter app
- Download configuration files automatically
- Generate `firebase_options.dart`

#### Option B: Manual Setup

**Android:**
1. Download `google-services.json` from Firebase Console
2. Place in `android/app/` directory
3. Ensure `android/build.gradle` has:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
   }
   ```
4. Ensure `android/app/build.gradle` has:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

**iOS:**
1. Download `GoogleService-Info.plist` from Firebase Console
2. Open `ios/Runner.xcworkspace` in Xcode
3. Drag `GoogleService-Info.plist` into Runner folder

### 3. Enable Firebase Services

In [Firebase Console](https://console.firebase.google.com/):

**Authentication:**
- Navigate to: Authentication → Sign-in method
- Enable: Email/Password
- Save

**Firestore Database:**
- Navigate to: Firestore Database
- Click: Create database
- Choose: Start in test mode (for development)
- Select your region
- Create

**Firebase Storage:**
- Navigate to: Storage
- Click: Get started
- Start in test mode (for development)
- Done

### 4. Update Security Rules (Important!)

**Firestore Rules (Development):**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**Storage Rules (Development):**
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

### 5. Run Your App
```bash
# Check for errors
flutter doctor

# Run on connected device
flutter run

# Run on specific device
flutter devices
flutter run -d <device-id>
```

## Testing Real-Time Features

### Test 1: Authentication
1. Run the app
2. Click "Sign Up"
3. Enter email: `test@example.com`
4. Enter password: `password123`
5. Click "Sign Up"
6. You should be logged in and see the tasks screen

### Test 2: Real-Time Sync (Single Device)
1. Log in to your account
2. Add a task: "Buy groceries"
3. Open Firebase Console → Firestore
4. Watch the task appear in real-time
5. Edit the task in Firebase Console
6. Watch your app update automatically!

### Test 3: Multi-Device Sync
1. Run app on Device 1 (emulator)
   ```bash
   flutter run -d emulator-5554
   ```
2. Run app on Device 2 (Chrome)
   ```bash
   flutter run -d chrome
   ```
3. Log in with same account on both
4. Add task on Device 1
5. Watch it appear instantly on Device 2!
6. Toggle completion on Device 2
7. Watch Device 1 update automatically!

### Test 4: View All Users' Tasks
1. Click the person/people icon in the app bar
2. This toggles between "My tasks" and "All tasks"
3. Create multiple accounts to see tasks from different users

## Troubleshooting

### Error: "Default FirebaseApp is not initialized"
**Fix**: Ensure you have `google-services.json` in `android/app/`

### Error: "PERMISSION_DENIED"
**Fix**: Check Firestore security rules allow authenticated access

### Error: "MissingPluginException"
**Fix**: Run `flutter clean` then `flutter pub get`

### Tasks not updating in real-time
**Fix**: Ensure you're using `.snapshots()` not `.get()` in Firestore queries

### Can't sign up
**Fix**: Check Firebase Console → Authentication → Email/Password is enabled

## Firebase Console Locations

- **Project Overview**: https://console.firebase.google.com/
- **Authentication**: Project → Authentication
- **Firestore**: Project → Firestore Database
- **Storage**: Project → Storage
- **Usage & Billing**: Project → Usage and billing

## Important Notes

⚠️ **Security**: The current rules are for development only. Update them before production!

⚠️ **Costs**: Firebase free tier includes:
- 10GB Cloud Firestore storage
- 50K document reads/day
- 20K document writes/day
- 20K document deletes/day

💡 **Tip**: Use Firebase Local Emulator Suite for offline development

## Next Steps

1. ✅ Complete Firebase setup
2. ✅ Test authentication
3. ✅ Test real-time sync
4. ✅ Record video demonstration
5. ✅ Update README with your video link
6. 🎓 Submit your project!

---

Need help? Check the main README.md for detailed documentation.
