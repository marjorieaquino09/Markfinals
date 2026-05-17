import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final bool isTask;

  const AddNoteScreen({super.key, required this.isTask});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController controller = TextEditingController();
  bool _isSaving = false; // Indicator para sa loading state

  /// FUNCTION: I-save ang data sa Firestore
  Future<void> _saveToFirebase() async {
    final text = controller.text.trim();

    if (text.isEmpty) {
      Navigator.pop(context);
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Dito papasok ang data sa Firestore collection na 'notes'
      await FirebaseFirestore.instance.collection('notes').add({
        'text': text,
        'isTask': widget.isTask,
        'createdAt': FieldValue.serverTimestamp(), // Ginagamit para sa sorting
        'isDone': false, // Default value para sa tasks
      });

      if (mounted) {
        Navigator.pop(context); // Balik sa HomeScreen kapag success
      }
    } catch (e) {
      setState(() => _isSaving = false);

      // I-notify ang user kung may error (hal. walang internet)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826),
      body: Stack(
        children: [
          // Background Glow Effect
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3B82F6).withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar (Back Button and Done Button)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      _isSaving
                          ? const Padding(
                              padding: EdgeInsets.only(right: 20),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF3B82F6),
                                ),
                              ),
                            )
                          : TextButton(
                              onPressed: _saveToFirebase,
                              child: const Text(
                                "Done",
                                style: TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),

                // Text Input Field
                Padding(
                  padding: const EdgeInsets.all(25),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: const Color(0xFF3B82F6).withOpacity(0.5),
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      maxLines: 10,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      decoration: InputDecoration(
                        hintText: widget.isTask ? "Add Task..." : "Add Note...",
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.2),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
