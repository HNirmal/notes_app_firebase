import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class Note {
  String id;
  String title;
  String content;
  DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
  };

  static Note fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  List<Note> _notes = [];
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _saveNote() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String title = _titleController.text.trim();
    String note = _noteController.text.trim();

    if (title.isNotEmpty && note.isNotEmpty) {
      final dbRef = FirebaseDatabase.instance.ref('notes/${user.uid}');
      if (_editingIndex == null) {
        final newNoteRef = dbRef.push();
        await newNoteRef.set({
          'id': newNoteRef.key,
          'title': title,
          'content': note,
          'createdAt': DateTime.now().toIso8601String(),
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Note Saved!')));
      } else {
        final noteId = _notes[_editingIndex!].id;
        await dbRef.child(noteId).set({
          'id': noteId,
          'title': title,
          'content': note,
          'createdAt': DateTime.now().toIso8601String(),
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Note Updated!')));
        _editingIndex = null;
      }
      _titleController.clear();
      _noteController.clear();
      await _loadNotes();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both title and note')),
      );
    }
  }

  void _editNote(int index) {
    setState(() {
      _editingIndex = index;
      _titleController.text = _notes[index].title;
      _noteController.text = _notes[index].content;
    });
  }

  Future<void> _deleteNote(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final noteId = _notes[index].id;
    final dbRef = FirebaseDatabase.instance.ref('notes/${user.uid}/$noteId');
    await dbRef.remove();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Note Deleted!')));
    if (_editingIndex == index) {
      _editingIndex = null;
      _titleController.clear();
      _noteController.clear();
    }
    await _loadNotes();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _loadNotes() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final dbRef = FirebaseDatabase.instance.ref('notes/${user.uid}');
    final snapshot = await dbRef.get();

    List<Note> loadedNotes = [];
    if (snapshot.exists && snapshot.value != null) {
      // Accept both Map<dynamic, dynamic> and Map<String, dynamic>
      if (snapshot.value is Map) {
        final rawMap = snapshot.value as Map;
        rawMap.forEach((key, value) {
          try {
            loadedNotes.add(Note.fromJson(Map<String, dynamic>.from(value)));
          } catch (e) {
            // Optionally log or ignore malformed notes
          }
        });
      }
    }
    setState(() {
      _notes = loadedNotes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE3E6FF), Color(0xFFF8F9FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row (Logout)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.open_in_new,
                          color: Color(0xFF6C63FF),
                        ),
                        onPressed: _logout,
                        tooltip: 'Logout',
                      ),
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Title
                  Center(
                    child: Text(
                      _editingIndex == null ? 'Add Note' : 'Edit Note',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C63FF),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Note Input Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          decoration: InputDecoration(
                            hintText: 'Title',
                            filled: true,
                            fillColor: const Color(0xFFF3F4FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _noteController,
                          decoration: InputDecoration(
                            hintText: 'Write your note here...',
                            filled: true,
                            fillColor: const Color(0xFFF3F4FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          maxLines: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Save Note Button
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF5F5FFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _saveNote,
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _editingIndex == null
                                      ? Icons.add
                                      : Icons.save,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _editingIndex == null
                                      ? 'Save Note'
                                      : 'Update Note',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // My Notes Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                      Text(
                        '${_notes.length} notes',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Notes List
                  ..._notes.isEmpty
                      ? [
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Text(
                                'No notes yet. Add one!',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ]
                      : _notes.asMap().entries.map((entry) {
                          int idx = entry.key;
                          Note note = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              title: Text(
                                note.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6C63FF),
                                ),
                              ),
                              subtitle: Text(
                                note.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Color(0xFF6C63FF),
                                    ),
                                    onPressed: () => _editNote(idx),
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () => _deleteNote(idx),
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              dense: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              subtitleTextStyle: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: Color(
                                  0xFF6C63FF,
                                ).withOpacity(0.15),
                                child: Text(
                                  note.title.isNotEmpty
                                      ? note.title[0].toUpperCase()
                                      : '',
                                  style: const TextStyle(
                                    color: Color(0xFF6C63FF),
                                  ),
                                ),
                              ),
                              // Show date at the bottom right
                              // Use a Stack for custom layout if needed
                            ),
                          );
                        }).toList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
