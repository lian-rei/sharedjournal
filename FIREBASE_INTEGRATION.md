# Shared Weekly Journal - Firebase Integration

## Firebase Services Configured

### ✅ Firebase Authentication
- **Status**: Configured with real API keys
- **Features**:
  - Email/password authentication
  - User registration and login
  - Password reset functionality
  - User profile management

### ✅ Cloud Firestore
- **Status**: Enabled and configured
- **Collections**:
  - `users` - User profiles with partner linking
  - `entries` - Journal entries with tags and timestamps
- **Security Rules**: Deployed with proper access control
- **Features**:
  - Real-time data synchronization
  - Partner linking system
  - Weekly entry filtering for "Our Letters"

### ✅ Firebase Hosting
- **Status**: Deployed and live
- **URL**: https://journal-app-f31e3.web.app
- **Configuration**: Single-page app routing

## Firebase Project Details

- **Project ID**: journal-app-f31e3
- **Web App ID**: 1:798893549722:web:e6ffd15fd68f9e8ba81723
- **Android App ID**: 1:798893549722:android:efc1a70ea77b0a1da81723

## Setup Instructions

### For New Developers

1. **Install Firebase CLI**:
   ```bash
   npm install -g firebase-tools
   firebase login
   ```

2. **Clone and setup**:
   ```bash
   git clone <repository>
   cd shared_journal
   flutter pub get
   ```

3. **Firebase configuration**:
   - The `firebase_options.dart` file contains real API keys
   - Firestore security rules are deployed
   - Hosting is configured

### To Enable Authentication (if needed)

Visit [Firebase Console](https://console.firebase.google.com/project/journal-app-f31e3/authentication) and:
1. Go to Authentication > Sign-in method
2. Enable "Email/Password" provider

## Architecture

### Services Layer
- `AuthService` - Firebase Authentication wrapper
- `DatabaseService` - Firestore operations with security

### Data Models
- `UserModel` - User profile with partner linking
- `JournalEntry` - Journal entries with metadata

### Views
- Authentication flow (Login/Register)
- Journal management (Draft, My Story, Our Letters)
- Partner linking system

## Security

Firestore security rules ensure:
- Users can only access their own data
- Partners can read each other's weekly entries
- Proper authentication required for all operations

## Deployment

```bash
# Build for web
flutter build web --release

# Deploy to Firebase
firebase deploy --only hosting
```

## Testing

The app is live at: https://journal-app-f31e3.web.app

Test the following flows:
1. User registration
2. Login/logout
3. Creating journal entries
4. Partner code generation and linking
5. Viewing partner's weekly entries