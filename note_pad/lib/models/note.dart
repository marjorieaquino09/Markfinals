import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  String id;
  String text;
  bool isTask;
  bool isDone;
  bool isPinned;
  DateTime? createdAt;

  Note({
    required this.id,
    required this.text,
    this.isTask = false,
    this.isDone = false,
    this.isPinned = false,
    this.createdAt,
  });

  factory Note.fromMap(String id, Map<String, dynamic> data) {
    return Note(
      id: id,
      text: data['text'] ?? '',
      isTask: data['isTask'] ?? false,
      isDone: data['isDone'] ?? false,
      isPinned: data['isPinned'] ?? false,

      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isTask': isTask,
      'isDone': isDone,
      'isPinned': isPinned,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
