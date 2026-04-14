# Chat App — Real-Time Messaging

A Flutter real-time 1-to-1 chat application powered by Firebase Auth and Cloud Firestore.

---

## Overview

A clean, minimal chat app where users can sign up, browse other users, start conversations, and exchange messages in real time. All messages and conversations are stored in Firestore and synced live across devices.

---

## Features

- **Authentication** — Email/password sign-up and login via Firebase Auth
- **User Directory** — Browse all registered users to start a new conversation
- **Conversations** — Create and manage 1-to-1 conversations between users
- **Real-time Messaging** — Messages appear instantly using Firestore live snapshots
- **Read Receipts** — Messages track `isRead` status per recipient
- **Unread Count** — Each conversation shows the number of unread messages for the current user
- **Auth Gate** — Automatically routes between login and home based on auth state

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart SDK ≥ 3.11.0) |
| Auth | Firebase Auth `^6.2.0` |
| Database | Cloud Firestore `^6.1.3` |
| Icons | Cupertino Icons `^1.0.8` |

---

## Project Structure

```
lib/
├── main.dart                      # App entry, Firebase init, AuthGate routing
├── firebase_options.dart          # Firebase config
├── models/
│   ├── user.dart                  # User model
│   ├── message.dart               # Message model (senderId, receiverId, isRead, date)
│   ├── conversation.dart          # Conversation model with message list helpers
│   └── models.dart                # Barrel export
├── screens/
│   ├── auth_screen.dart           # Login / sign-up
│   ├── home_screen.dart           # Conversations list
│   ├── chat_screen.dart           # Message thread view
│   └── screens.dart               # Barrel export
└── services/
    ├── auth_service.dart          # Firebase Auth wrappers
    ├── user_service.dart          # Firestore user CRUD
    ├── message_service.dart       # Firestore message / conversation CRUD
    └── services.dart              # Barrel export
```

---

## Data Models

```dart
User {
  id       : String
  name     : String
  email    : String
}

Message {
  id         : String
  text       : String
  senderId   : String
  receiverId : String
  date       : DateTime
  isRead     : bool
}

Conversation {
  id               : String
  participantAId   : String
  participantBId   : String
  messages         : List<Message>
  lastActivityAt   : DateTime
}
```

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.11.0
- A Firebase project with **Authentication** (Email/Password) and **Cloud Firestore** enabled

### Setup

1. **Clone the repository**
   ```bash
   git clone <repo-url>
   cd chat_clone
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Enable Email/Password authentication
   - Enable Cloud Firestore
   - Run `flutterfire configure` to generate `lib/firebase_options.dart`

4. **Run the app**
   ```bash
   flutter run
   ```

---

## Architecture Notes

- **AuthGate** listens to `FirebaseAuth.authStateChanges()` and routes to either `AuthScreen` or `HomeScreen`
- If a user is authenticated but has no Firestore document (edge case), the app signs them out automatically
- `Conversation.unreadCount(userId)` computes unread messages locally from the message list
- Models use `copyWith` for immutable updates and override `==` / `hashCode` by `id`
