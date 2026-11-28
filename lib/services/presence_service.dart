import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  static final _db = FirebaseDatabase.instance;
  static final _auth = FirebaseAuth.instance;
  static StreamSubscription? _connSub;
  static DatabaseReference? _ref;

  static Future<void> start() async {
    final user = _auth.currentUser;
    if (user == null) return;
    _ref = _db.ref('status/${user.uid}');
    _connSub = _db.ref('.info/connected').onValue.listen((event) async {
      if (event.snapshot.value == true) {
        await _ref!.onDisconnect().set({
          'state': 'offline',
          'lastSeen': ServerValue.timestamp
        });
        await _ref!.set({
          'state': 'online',
          'lastSeen': ServerValue.timestamp
        });
      }
    });
  }

  static Future<void> setOnline() async {
    if (_ref != null) {
      await _ref!.set({'state': 'online', 'lastSeen': ServerValue.timestamp});
    }
  }

  static Future<void> setOffline() async {
    if (_ref != null) {
      await _ref!.set({'state': 'offline', 'lastSeen': ServerValue.timestamp});
    }
  }

  static Future<void> stop() async {
    await _connSub?.cancel();
    await _ref?.onDisconnect().cancel();
    await _ref?.set({'state': 'offline', 'lastSeen': ServerValue.timestamp});
    _ref = null;
  }
}
