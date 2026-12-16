import 'package:flutter/material.dart';

import '../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  final AppDataStore store;

  const EditProfileScreen({super.key, required this.store});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _collegeCtrl;
  late final TextEditingController _courseCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.store.userName);
    _emailCtrl = TextEditingController(text: widget.store.userEmail);
    _collegeCtrl = TextEditingController(text: widget.store.userCollege);
    _courseCtrl = TextEditingController(text: widget.store.userCourse);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _collegeCtrl.dispose();
    _courseCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and email are required.')),
      );
      return;
    }
    widget.store.userName = _nameCtrl.text.trim();
    widget.store.userEmail = _emailCtrl.text.trim();
    widget.store.userCollege = _collegeCtrl.text.trim();
    widget.store.userCourse = _courseCtrl.text.trim();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _collegeCtrl,
              decoration: const InputDecoration(labelText: 'College / School'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _courseCtrl,
              decoration: const InputDecoration(labelText: 'Course / Major'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _save,
              child: const Text('Save Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoDocumentScreen extends StatelessWidget {
  final String title;
  final List<({String heading, String body})> sections;

  const InfoDocumentScreen({
    super.key,
    required this.title,
    required this.sections,
  });

  factory InfoDocumentScreen.help() => const InfoDocumentScreen(
    title: 'Help & Support',
    sections: [
      (
        heading: 'Offline Mode',
        body: 'All notes, flashcards, quizzes, and planner tasks work offline using the built-in Smart Local Engine.',
      ),
      (
        heading: 'Backend Sync & Gemini AI',
        body: 'Add your Backend URL or personal Gemini API key in Settings to sync and use cloud Gemini AI.',
      ),
      (
        heading: 'Contact Support',
        body: 'Need help? Reach us at support@cognistudy.app.',
      ),
    ],
  );

  factory InfoDocumentScreen.about() => const InfoDocumentScreen(
    title: 'About Us',
    sections: [
      (
        heading: 'CogniStudy AI Mobile',
        body: 'Version 1.0.0 — A clean, mobile-balanced AI study companion for notes, active recall flashcards, quizzes, mind maps, and focus planning.',
      ),
    ],
  );

  factory InfoDocumentScreen.privacy() => const InfoDocumentScreen(
    title: 'Privacy Policy',
    sections: [
      (
        heading: 'Local-First Storage',
        body: 'Your study notes, recordings, and personal API keys are stored locally on your device and only sent to your configured backend when syncing.',
      ),
    ],
  );

  factory InfoDocumentScreen.terms() => const InfoDocumentScreen(
    title: 'Terms & Conditions',
    sections: [
      (
        heading: 'Usage Terms',
        body: 'CogniStudy AI is designed for educational study support. Always verify critical academic or exam material against your course syllabus.',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sections.length,
          itemBuilder: (_, idx) {
            final s = sections[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.heading,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(s.body, style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
