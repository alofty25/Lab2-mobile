import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/last_seen.dart';
import 'chat_screen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buddies')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error loading buddies'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No buddies found'));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return BuddyTile(data: data, id: docs[index].id);
            },
          );
        },
      ),
    );
  }
}

class BuddyTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final String id;

  const BuddyTile({super.key, required this.data, required this.id});

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser?.uid;
    final isMe = id == myId;
    final name = data['name'] ?? '';
    final gamingStyle = data['gamingStyle'] ?? '';

    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        String statusText = 'never seen';
        Color statusColor = Colors.grey;

        if (snapshot.hasData && snapshot.data!.snapshot.value is Map) {
          final val = snapshot.data!.snapshot.value as Map;
          final state = val['state'];
          final lastSeen = val['lastSeen'] as int?;
          if (state == 'online') {
            statusText = 'Online';
            statusColor = Colors.green;
          } else {
            statusText = 'Last seen ${lastSeenText(lastSeen)}';
          }
        }

        return ListTile(
          title: Text('$name${isMe ? ' (you)' : ''}'),
          subtitle: Text('$gamingStyle\n$statusText'),
          isThreeLine: true,
          trailing: Icon(Icons.circle, color: statusColor, size: 12),
          onTap: isMe ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChatScreen(peerId: id, peerName: name)),
            );
          },
        );
      },
    );
  }
}
