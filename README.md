# GameWorld App

> **Lab 6 (Sensors, Location & Nearby Cafes):** see [LAB6.md](LAB6.md) for what was implemented and how to test it.

## Security Rules Setup

**Firestore Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null 
                            && request.auth.uid == userId 
                            && request.resource.data.userId == userId 
                            && request.resource.data.name is string 
                            && request.resource.data.name.size() > 0 
                            && request.resource.data.name.size() <= 50;
    }
    match /chats/{chatId}/messages/{messageId} {
      allow read, create: if request.auth != null 
                          && request.auth.uid in chatId.split('_') 
                          && request.resource.data.from == request.auth.uid 
                          && request.resource.data.text.size() > 0 
                          && request.resource.data.text.size() <= 500 
                          && request.resource.data.sentAt == request.time;
      allow update, delete: if false;
    }
  }
}
```

**Realtime Database Rules:**
```json
{
  "rules": {
    "status": {
      "$uid": {
        ".read": "auth != null",
        ".write": "auth.uid === $uid",
        ".validate": "newData.child('state').val() === 'online' || newData.child('state').val() === 'offline' && newData.child('lastSeen').isNumber()"
      }
    }
  }
}
```

## Lab Questions

**(a)** Presence uses Realtime Database because it supports native `onDisconnect()` handlers which trigger exactly when a client's socket drops, whereas Firestore does not have an `onDisconnect` equivalent feature.

**(b)** The rule `request.auth.uid == userId` restricts writes strictly to the signed-in user's own document. Without it, traveler A could arbitrarily modify traveler B's document data.

**(c) Third Traveler Rule:** The chat rule `request.auth.uid in chatId.split('_')` explicitly prevents a third traveler from reading or writing messages in a private chat they do not belong to.
