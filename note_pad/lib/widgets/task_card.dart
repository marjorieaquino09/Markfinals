import 'package:flutter/material.dart';
import '../models/note.dart';

class TaskCard extends StatelessWidget {
  final Note note;
  final VoidCallback onToggle;

  const TaskCard({super.key, required this.note, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: note.isDone
            ? const Color(0xFF0F172A) // Mas madilim kapag tapos na
            : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: note.isDone
              ? Colors.cyanAccent.withOpacity(0.1)
              : Colors.transparent,
        ),
      ),
      child: ListTile(
        onTap: onToggle, // Pwede i-tap kahit saan sa row
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Transform.scale(
          scale: 1.2,
          child: Checkbox(
            value: note.isDone,
            activeColor: Colors.cyanAccent,
            checkColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            side: BorderSide(color: Colors.blueGrey[400]!, width: 2),
            onChanged: (_) => onToggle(),
          ),
        ),
        title: Text(
          note.text,
          style: TextStyle(
            color: note.isDone ? Colors.blueGrey[600] : Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 15,
            decoration: note.isDone ? TextDecoration.lineThrough : null,
            decorationColor: Colors.cyanAccent,
            decorationThickness: 2,
          ),
        ),
        trailing: Icon(
          Icons.drag_indicator_rounded,
          color: Colors.blueGrey[700],
          size: 20,
        ),
      ),
    );
  }
}
