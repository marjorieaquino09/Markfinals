import 'package:flutter/material.dart';
import 'note.dart';

class TaskCard extends StatelessWidget {
  final Note note;
  final VoidCallback onToggle;

  const TaskCard({
    super.key,
    required this.note,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: note.isDone,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          note.text,
          style: TextStyle(
            decoration:
                note.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}