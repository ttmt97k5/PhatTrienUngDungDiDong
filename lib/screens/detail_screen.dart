import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

class DetailScreen extends StatefulWidget {
  final Note? note;

  const DetailScreen({super.key, this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
    }
  }

  Future<void> saveNote() async {
    if (titleController.text.isEmpty && contentController.text.isEmpty) return;

    final notes = await StorageService.getNotes();

    if (widget.note != null) {
      // update
      final index = notes.indexWhere((n) => n.id == widget.note!.id);
      if (index != -1) {
        notes[index] = Note(
          id: widget.note!.id,
          title: titleController.text,
          content: contentController.text,
          createdAt: DateTime.now(),
        );
      }
    } else {
      // create
      notes.add(
        Note(
          id: DateTime.now().toString(),
          title: titleController.text,
          content: contentController.text,
          createdAt: DateTime.now(),
        ),
      );
    }

    await StorageService.saveNotes(notes);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await saveNote(); // 👈 lưu khi bấm back
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Ghi chú")),
        body: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: "Tiêu đề",
                  border: InputBorder.none,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(
                    hintText: "Nội dung...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
