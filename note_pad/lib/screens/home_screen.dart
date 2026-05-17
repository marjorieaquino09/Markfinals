import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';
import 'add_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // FIRESTORE ACTIONS
  void deleteNote(String id) {
    FirebaseFirestore.instance.collection('notes').doc(id).delete();
  }

  void togglePin(String id, bool currentStatus) {
    FirebaseFirestore.instance.collection('notes').doc(id).update({
      'isPinned': !currentStatus,
    });
  }

  void toggleDone(String id, bool currentStatus) {
    FirebaseFirestore.instance.collection('notes').doc(id).update({
      'isDone': !currentStatus,
    });
  }

  void _deleteAll() async {
    var collection = FirebaseFirestore.instance.collection('notes');
    var snapshots = await collection.get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1219),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            headerSection(),
            const SizedBox(height: 10),
            tabSwitcher(),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('notes')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError)
                    return const Center(
                      child: Text(
                        "May error sa pag-load",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allNotes = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return Note(
                      id: doc.id,
                      text: data['text'] ?? '',
                      isTask: data['isTask'] ?? false,
                      isPinned: data['isPinned'] ?? false,
                      isDone: data['isDone'] ?? false,
                    );
                  }).toList();

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      buildNotesGrid(allNotes.where((n) => !n.isTask).toList()),
                      buildTasksList(allNotes.where((n) => n.isTask).toList()),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton.small(
              heroTag: "del",
              onPressed: () => _confirmDeleteAll(),
              backgroundColor: Colors.redAccent.withOpacity(0.8),
              elevation: 0,
              child: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddNoteScreen(isTask: _tabController.index == 1),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "New Note",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI WIDGETS
  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("My", style: TextStyle(fontSize: 18, color: Colors.white54)),
              Text(
                "Notepad",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: Colors.white70,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget tabSwitcher() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: const Color(0xFF3B82F6),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        tabs: const [
          Tab(text: "Notes"),
          Tab(text: "Tasks"),
        ],
      ),
    );
  }

  Widget buildNotesGrid(List<Note> noteList) {
    // Sorting: Pinned notes first
    noteList.sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

    if (noteList.isEmpty) return emptyState("No notes yet");

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 0.9,
      ),
      itemCount: noteList.length,
      itemBuilder: (context, i) {
        final note = noteList[i];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: note.isPinned
                  ? const Color(0xFF3B82F6)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  note.text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // PIN BUTTON
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      color: note.isPinned
                          ? const Color(0xFF3B82F6)
                          : Colors.white24,
                      size: 20,
                    ),
                    onPressed: () => togglePin(note.id, note.isPinned),
                  ),
                  const SizedBox(width: 10),
                  // DELETE BUTTON
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white24,
                      size: 20,
                    ),
                    onPressed: () => deleteNote(note.id),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildTasksList(List<Note> taskList) {
    if (taskList.isEmpty) return emptyState("No tasks for today");

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 100),
      itemCount: taskList.length,
      itemBuilder: (context, i) {
        final task = taskList[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 5,
            ),
            leading: Checkbox(
              value: task.isDone,
              onChanged: (_) => toggleDone(task.id, task.isDone),
              activeColor: const Color(0xFF3B82F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              side: const BorderSide(color: Colors.white24, width: 2),
            ),
            title: Text(
              task.text,
              style: TextStyle(
                color: task.isDone ? Colors.white38 : Colors.white,
                decoration: task.isDone ? TextDecoration.lineThrough : null,
                fontSize: 16,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white24),
              onPressed: () => deleteNote(task.id),
            ),
          ),
        );
      },
    );
  }

  Widget emptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notes_rounded, size: 80, color: Colors.white10),
          const SizedBox(height: 15),
          Text(
            msg,
            style: const TextStyle(color: Colors.white24, fontSize: 18),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2B),
        title: const Text("Clear All?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Sigurado ka bang buburahin lahat ng notes at tasks sa cloud?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              _deleteAll();
              Navigator.pop(context);
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}
