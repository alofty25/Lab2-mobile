import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/presence_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;
  StreamSubscription<DocumentSnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _sub = FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((snapshot) {
        if (mounted) {
          setState(() {
            profile = snapshot.data();
            loaded = true;
          });
        }
      });
    } else {
      loaded = true;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await PresenceService.stop();
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          )
        ],
      ),
      body: !loaded
          ? const Center(child: CircularProgressIndicator())
          : profile == null
              ? const Center(child: Text('No profile yet'))
              : ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Text('Name: ${profile!['name']}', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Email: ${profile!['email']}', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Phone: ${profile!['phone']}', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Gaming Style: ${profile!['gamingStyle']}', style: const TextStyle(fontSize: 18)),
                  ],
                ),
    );
  }
}
