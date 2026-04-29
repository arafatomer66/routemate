import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/helpers/auth_storage.dart';

class ChatController extends GetxController {
  final String tripId;
  final bool tripStarted;

  ChatController({required this.tripId, required this.tripStarted});

  Stream<QuerySnapshot<Map<String, dynamic>>> stream() {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(tripId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots();
  }

  Future<void> send(String text) async {
    final masked = tripStarted ? text : _maskContacts(text);
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(tripId)
        .collection('messages')
        .add({
      'fromUserId': AuthStorage.userId,
      'text': masked,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  String _maskContacts(String input) {
    final phoneRegex = RegExp(r'(\+?880|0)?1[0-9]{9}');
    final emailRegex = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');
    return input
        .replaceAll(phoneRegex, '*** number hidden ***')
        .replaceAll(emailRegex, '*** email hidden ***');
  }
}
