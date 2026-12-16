import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';

class NoteEditorScreen extends StatefulWidget {
  final AppDataStore store;
  final StudyItem? existing;

  const NoteEditorScreen({super.key, required this.store, this.existing});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _catCtrl;
  late final TextEditingController _bodyCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _catCtrl = TextEditingController(
      text: widget.existing?.category ?? 'General',
    );
    _bodyCtrl = TextEditingController(text: widget.existing?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _catCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and note content are required.')),
      );
      return;
    }
    setState(() => _saving = true);
    final item = StudyItem(
      id:
          widget.existing?.id ??
          'note_${DateTime.now().millisecondsSinceEpoch}',
      type: StudyItemType.note,
      title: title,
      category: _catCtrl.text.trim().isEmpty ? 'General' : _catCtrl.text.trim(),
      date: 'Just now',
      progress: 100,
      isFavorite: widget.existing?.isFavorite ?? false,
      content: body,
    );
    final idx = widget.store.items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      widget.store.items[idx] = item;
    } else {
      widget.store.items.insert(0, item);
    }
    widget.store.history.insert(
      0,
      AppActivity(
        id: 'h_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Saved "$title"',
        type: 'Note Editor',
        date: 'Just now',
      ),
    );
    await widget.store.api.syncSaveItem(item);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Note Editor' : 'Edit Note'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(
              _saving ? 'Saving...' : 'Save',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Note Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject / Category',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyCtrl,
              maxLines: 14,
              decoration: const InputDecoration(
                labelText: 'Offline Note Content',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Offline & Sync'),
            ),
          ],
        ),
      ),
    );
  }
}
