import 'dart:async';

import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class ScannerVoiceScreen extends StatefulWidget {
  final AppDataStore store;
  final int initialTab; // 0 = Scanner, 1 = Voice Recorder

  const ScannerVoiceScreen({
    super.key,
    required this.store,
    this.initialTab = 0,
  });

  @override
  State<ScannerVoiceScreen> createState() => _ScannerVoiceScreenState();
}

class _ScannerVoiceScreenState extends State<ScannerVoiceScreen> {
  bool _recording = false;
  int _recordSeconds = 0;
  Timer? _timer;
  String _extractedText = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _simulateScan() {
    setState(() {
      _extractedText = 'Scanned Document (OCR): Photosynthesis converts light energy into chemical energy inside chloroplasts, producing glucose and oxygen.';
    });
    widget.store.downloads.insert(
      0,
      OfflineFileEntry(
        id: 'scan_${DateTime.now().millisecondsSinceEpoch}',
        name:
            'Scanned_Notes_${DateTime.now().hour}${DateTime.now().minute}.jpg',
        sizeLabel: '720 KB',
        type: 'Scan',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document scanned & saved offline!')),
    );
  }

  void _toggleRecording() {
    if (_recording) {
      _timer?.cancel();
      setState(() {
        _recording = false;
        _extractedText =
            'Offline Voice-to-Text Transcript (${_recordSeconds}s): Key lecture takeaway — Operating Systems manage CPU scheduling and virtual memory paging.';
      });
      widget.store.downloads.insert(
        0,
        OfflineFileEntry(
          id: 'aud_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Lecture_Recording_${_recordSeconds}s.m4a',
          sizeLabel: '1.4 MB',
          type: 'Audio',
        ),
      );
      return;
    }
    setState(() {
      _recording = true;
      _recordSeconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  void _saveTranscriptAsNote() {
    if (_extractedText.isEmpty) return;
    widget.store.items.insert(
      0,
      StudyItem(
        id: 'cap_${DateTime.now().millisecondsSinceEpoch}',
        type: StudyItemType.note,
        title: 'Captured Study Note',
        category: 'Scanner / Voice',
        date: 'Just now',
        progress: 100,
        content: _extractedText,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to My Notes & Library!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Scanner & Voice'),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.document_scanner_rounded),
                text: 'Document Scanner',
              ),
              Tab(icon: Icon(Icons.mic_rounded), text: 'Voice Recorder'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.camera_alt_rounded,
                            size: 52,
                            color: AppTheme.cyanAccent,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Camera Document Scanner',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Capture textbook pages or handwritten notes offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _simulateScan,
                              icon: const Icon(Icons.document_scanner_rounded),
                              label: const Text('Scan Page'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_extractedText.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _CapturedResultCard(
                      text: _extractedText,
                      onSave: _saveTranscriptAsNote,
                    ),
                  ],
                ],
              ),
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            _recording
                                ? Icons.graphic_eq_rounded
                                : Icons.mic_none_rounded,
                            size: 54,
                            color: _recording
                                ? AppTheme.roseAccent
                                : AppTheme.purpleAccent,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _recording
                                ? 'Recording: ${_recordSeconds}s'
                                : 'Lecture Voice Recorder',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Record locally and convert speech to text offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                backgroundColor: _recording
                                    ? AppTheme.roseAccent
                                    : null,
                              ),
                              onPressed: _toggleRecording,
                              icon: Icon(
                                _recording
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                              ),
                              label: Text(
                                _recording
                                    ? 'Stop & Transcribe'
                                    : 'Start Recording',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_extractedText.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _CapturedResultCard(
                      text: _extractedText,
                      onSave: _saveTranscriptAsNote,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapturedResultCard extends StatelessWidget {
  final String text;
  final VoidCallback onSave;

  const _CapturedResultCard({required this.text, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Extracted Text',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(text, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: onSave,
                icon: const Icon(Icons.bookmark_add_rounded),
                label: const Text('Save as Note'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
