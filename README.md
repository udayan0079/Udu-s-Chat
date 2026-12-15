# udu's chat

A clean, real-time Flutter messaging app powered by Firebase Auth & Cloud Firestore.

## 📱 Download Android App (APK)

👉 **[Download udus-chat.apk (v1.0.1)](https://github.com/udayan0079/Udu-s-Chat/raw/main/udus-chat.apk)**

*(Tap the link above on your Android phone to download and install directly.)*

## 💻 Source Code

👉 **[View Main App Code (`mobile_flutter/lib/main.dart`)](mobile_flutter/lib/main.dart)**

## Features
- **Authentication:** Gmail + Password (Sign Up / Log In / Forgot Password) and **Continue with Google**
- **Unique User ID:** Search friends by their unique User ID
- **Friend System & Groups:** Send, accept, decline, and unfriend requests; create groups with friends only
- **Messaging & Emoji:** Real-time chat, built-in emoji picker, swipe-to-reply, edit, delete for me / delete for everyone, and **Sending / Sent / Delivered / Seen** delivery indicators

## 🛠️ Developer Setup (Run from Source)

1. **Clone the repository**
   ```bash
   git clone https://github.com/udayan0079/Udu-s-Chat.git
   cd Udu-s-Chat/mobile_flutter
   ```
2. **Add Firebase Configuration**
   - Download `google-services.json` from your Firebase Console (`com.uduschat.app`)
   - Place it at `mobile_flutter/android/app/google-services.json` (see `google-services.json.template`)
   - Enable **Email/Password** and **Google** providers in Firebase Authentication
   - Deploy `firebase/firestore.rules` to Cloud Firestore
3. **Install dependencies, test & run**
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```
