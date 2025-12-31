# Shared Weekly Journal - Firebase Setup Guide

This Flutter app uses Firebase for authentication, Firestore database, and hosting. The Firebase project has been initialized with the project ID `journal-app-f31e3`.

## ✅ Firebase Project Already Connected

The Firebase CLI has been run and connected to project `journal-app-f31e3`. You now need to:

### 1. Get Your Firebase Config Values

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select project `journal-app-f31e3`
3. Go to Project Settings > General > Your apps
4. Add apps for each platform you want to support (Web, Android, iOS)
5. Copy the config values and replace the placeholders in `lib/firebase_options.dart`

### 2. Update firebase_options.dart

Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase config:

```dart
// For Web:
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSy...', // From Firebase Console
  appId: '1:123456789...', // From Firebase Console
  messagingSenderId: '123456789', // From Firebase Console
  projectId: 'journal-app-f31e3',
  authDomain: 'journal-app-f31e3.firebaseapp.com',
  storageBucket: 'journal-app-f31e3.appspot.com',
  measurementId: 'G-XXXXXXXXXX', // From Firebase Console (if using Analytics)
);

// Similar for Android, iOS, etc.
```

### 3. Enable Required Firebase Services

Make sure these services are enabled in your Firebase Console:

#### Authentication
- Go to Authentication > Sign-in method
- Enable "Email/Password" provider

#### Firestore Database
- Go to Firestore Database
- Click "Create database"
- Choose "Start in test mode" (update rules later for production)

#### Storage (Optional - for future features)
- Go to Storage
- Click "Get started"
- Set up storage bucket

### 4. Security Rules (Important!)

Update your Firestore security rules in the Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }

    // Users can read/write their own entries
    match /entries/{entryId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }

    // Users can read partner's entries (for "Our Letters")
    match /entries/{entryId} {
      allow read: if request.auth != null &&
        exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.partnerId ==
        resource.data.userId;
    }
  }
}
```

## 🚀 Running the App

### For Development
```bash
flutter pub get
flutter run
```

### For Web Deployment
```bash
flutter build web
firebase deploy --only hosting
```

## 📋 Current Firebase Configuration

- ✅ Firebase CLI installed
- ✅ Project connected: `journal-app-f31e3`
- ✅ Hosting configured in `firebase.json`
- ✅ Data Connect set up (for future use)
- 🔄 **ACTION NEEDED**: Update `firebase_options.dart` with real config values

## 🐛 Troubleshooting

- **"Firebase project not found"**: Make sure you're logged into Firebase CLI: `firebase login`
- **"Config values not working"**: Double-check you copied the correct values from Firebase Console
- **"Permission denied"**: Update Firestore security rules
- **Web app not loading**: Make sure hosting is deployed: `firebase deploy --only hosting`

## 📚 Next Steps

1. **Complete Firebase config** by updating `firebase_options.dart`
2. **Test authentication** - register/login should work
3. **Test database** - journal entries should save/load
4. **Deploy to web** when ready
5. **Set up proper security rules** for production

For more help, check the [Firebase documentation](https://firebase.google.com/docs) and [FlutterFire documentation](https://firebase.google.com/docs/flutter).