import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../services/note_storage.dart';

class EditNoteScreen extends StatefulWidget {
  final Note? note;
  const EditNoteScreen({super.key, this.note});

  @override
  State<EditNoteScreen> createState() =>
      _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController contentCtrl;

  @override
  void initState() {
    super.initState();
    titleCtrl =
        TextEditingController(text: widget.note?.title ?? '');
    contentCtrl =
        TextEditingController(text: widget.note?.content ?? '');
  }

  /// Tự động lưu ghi chú khi rời khỏi màn hình
  Future<void> _autoSave() async {
    final notes = await NoteStorage.loadNotes();

    // Nếu tạo mới nhưng chưa nhập gì thì không lưu
    if (widget.note == null &&
        titleCtrl.text.trim().isEmpty &&
        contentCtrl.text.trim().isEmpty) {
      return;
    }

    if (widget.note == null) {
      // Tạo ghi chú mới
      notes.add(
        Note(
          id: const Uuid().v4(),
          title: titleCtrl.text.trim(),
          content: contentCtrl.text.trim(),
          updatedAt: DateTime.now(),
        ),
      );
    } else {
      // Cập nhật ghi chú cũ
      widget.note!
        ..title = titleCtrl.text
        ..content = contentCtrl.text
        ..updatedAt = DateTime.now();
    }

    await NoteStorage.saveNotes(notes);
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _autoSave();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.note == null ? 'Tạo ghi chú' : 'Chỉnh sửa ghi chú'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              await _autoSave();
              if (mounted) {
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Đã lưu',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  hintText: 'Tiêu đề',
                  border: InputBorder.none,
                ),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall,
              ),
              Expanded(
                child: TextField(
                  controller: contentCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Nội dung...',
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                  expands: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}