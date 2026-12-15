# udu's chat

A clean, real-time Android & cross-platform **Flutter** messaging app powered by **Firebase Authentication** and **Cloud Firestore**.

## 📱 Download Android App (APK)

👉 **[Download udus-chat.apk (v1.0.4)](https://github.com/udayan0079/Udu-s-Chat/raw/main/udus-chat.apk)**

*(Tap the link above on your Android phone to download and install directly. You may need to allow "Install from unknown sources" on first install.)*

---

## 📸 App Preview

![udu's chat App Screenshots](docs/screenshots.png)

*(From left to right: Chats Home • User Search & Add Friend • Friends & Requests • Friends-Only Group Creation • Real-Time Chat with Delivery/Seen Status)*

---

## 💻 Quick Code Links
- **Main Application & UI:** [`mobile_flutter/lib/main.dart`](mobile_flutter/lib/main.dart)
- **Widget Tests:** [`mobile_flutter/test/widget_test.dart`](mobile_flutter/test/widget_test.dart)
- **Firestore Security Rules:** [`firebase/firestore.rules`](firebase/firestore.rules)
- **Firebase Config Template:** [`mobile_flutter/android/app/google-services.json.template`](mobile_flutter/android/app/google-services.json.template)

---

## ✨ Features
- **Secure Authentication:**
  - **Continue with Google** (native Android Google Sign-In + Web popup support)
  - **Gmail + Password** (Sign Up, Log In, and Forgot Password reset link)
- **Unique User ID System:**
  - Every account claims a globally unique User ID (verified against Firestore)
  - Search registered users by User ID directly from the **Chats** tab
- **Friend System & Friends-Only Groups:**
  - Send, accept, decline, and unfriend requests from the **Friends** tab
  - Create group chats using **only accepted friends** from your Friend List
- **Real-Time Messaging & Emoji:**
  - Built-in emoji picker
  - **Swipe right** on any message to reply
  - **Long-press** your own message to **Edit**, **Delete for Everyone**, or **Delete for Me** (other users' messages: **Delete for Me**)
  - Live message states: **`Sending`** (offline) → **`Sent`** → **`Delivered`** → **`Seen`**
  - Light & Dark theme toggle in **Settings**

---

## 📖 How to Use the App
1. **Sign In / Sign Up:** Open the app and tap **Continue with Google** (or sign up with your `@gmail.com` and a 6+ character password).
2. **Claim Your Unique User ID:** Choose a unique User ID (e.g., `udayan07`) so friends can search for you.
3. **Find & Add Friends:** Type a friend's User ID in the **Search chats or User ID...** bar on the Chats screen. Tap the **Add Friend** icon (`person_add`) to send a request, or tap the user card to message directly.
4. **Manage Requests:** Open the **Friends** tab to Accept/Decline incoming requests or Unfriend existing contacts.
5. **Create a Group:** Tap the **New Group** icon in the top-right corner of **Chats**, enter a group name, select friends from your Friend List, and start chatting.
6. **Message Actions:**
   - **Swipe right** on a message bubble to reply.
   - **Long-press** a message bubble to **Edit** or **Delete** (`Delete for Everyone` / `Delete for Me`).

---

## 🏗️ Architecture & Project Structure

```text
Udu-s-Chat/
├── mobile_flutter/
│   ├── lib/main.dart                        # AuthGate, SplashScreen, HomeScreen, ChatScreen
│   ├── test/widget_test.dart                # Widget tests
│   ├── assets/                              # App logo & splash assets
│   └── android/app/
│       └── google-services.json.template    # Firebase Android config template
├── firebase/
│   ├── firestore.rules                      # Row-level Firestore security rules
│   └── storage.rules                        # Storage security rules
├── docs/
│   └── screenshots.png                      # Combined app UI preview
└── udus-chat.apk                            # Pre-built release APK (v1.0.4)
```

### Cloud Firestore Schema
- `users/{uid}` — `{ uid, email, displayName, displayNameLower, about, isOnline, lastSeenAt }`
- `friend_requests/{sortedUidPair}` — `{ id, fromUid, fromName, toUid, toName, participants, status: 'PENDING' | 'ACCEPTED', createdAt }`
- `chats/{chatId}` — `{ type: 'DIRECT' | 'GROUP', title, participantIds, adminIds, participantNames, lastMessagePreview, lastMessageSenderId, lastMessageStatus, lastMessageTime }`
  - `messages/{messageId}` — `{ id, chatId, senderId, senderName, type: 'TEXT', text, replyToMessageId, replyToSenderName, replyToPreview, deletedFor, deletedForEveryone, edited, status: 'SENT' | 'DELIVERED' | 'READ', createdAt }`

---

## 🛠️ Developer Setup (Build from Source)

### Prerequisites
- Flutter SDK (`^3.47.5` / Dart `^3.13.4`)
- Android Studio / Android SDK (JDK 17+)
- A Firebase project with **Authentication** (Email/Password + Google) and **Cloud Firestore** enabled

### Steps
1. **Clone the repository**
   ```bash
   git clone https://github.com/udayan0079/Udu-s-Chat.git
   cd Udu-s-Chat/mobile_flutter
   ```
2. **Configure Firebase**
   - Register your Android app (`com.uduschat.app`) in Firebase Console with your debug/release SHA-1 & SHA-256 fingerprints.
   - Download `google-services.json` and place it at `mobile_flutter/android/app/google-services.json` (see `google-services.json.template`).
   - Deploy `firebase/firestore.rules` in Firebase Console → Firestore Database → Rules.
3. **Install dependencies, verify & run**
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```
4. **Build release APK**
   ```bash
   flutter build apk --release
   ```
