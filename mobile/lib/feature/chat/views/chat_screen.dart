import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/helpers/auth_storage.dart';

class ChatScreen extends StatelessWidget {
  final String tripId;
  final String otherName;
  final bool tripStarted;

  const ChatScreen({
    super.key,
    required this.tripId,
    required this.otherName,
    required this.tripStarted,
  });

  static const _quickReplies = [
    'On the way',
    "I'm here",
    '5 min late',
    'Where are you?',
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.put(
      ChatController(tripId: tripId, tripStarted: tripStarted),
      tag: tripId,
    );
    final input = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(otherName),
            if (!tripStarted)
              const Text('Phone numbers hidden until trip starts',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: c.stream(),
              builder: (_, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Say hi.'));
                }
                final me = AuthStorage.userId;
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final m = docs[i].data();
                    final mine = m['fromUserId'] == me;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          m['text'] ?? '',
                          style: TextStyle(
                              color:
                                  mine ? Colors.white : AppColors.textPrimary),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _quickReplies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(_quickReplies[i]),
                onPressed: () => c.send(_quickReplies[i]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    decoration: const InputDecoration(hintText: 'Type a message…'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    final text = input.text.trim();
                    if (text.isEmpty) return;
                    c.send(text);
                    input.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
