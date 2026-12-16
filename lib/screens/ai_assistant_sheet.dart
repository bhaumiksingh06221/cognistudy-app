import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AiAssistantSheet extends StatefulWidget {
  final AppDataStore store;

  const AiAssistantSheet({super.key, required this.store});

  @override
  State<AiAssistantSheet> createState() => _AiAssistantSheetState();
}

class _AiAssistantSheetState extends State<AiAssistantSheet> {
  final TextEditingController _msgCtrl = TextEditingController();
  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text: 'Hi! Ask me anything about your study notes or exam topics.',
    ),
  ];
  bool _sending = false;

  static const List<String> _quickPrompts = [
    'Explain ATP simply',
    'Give me 3 quiz tips',
    'How to use Cornell notes?',
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _msgCtrl.text).trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _messages.add((isUser: true, text: text));
      if (preset == null) _msgCtrl.clear();
      _sending = true;
    });
    final reply = await widget.store.api.chatWithTutor(text);
    if (!mounted) return;
    setState(() {
      _messages.add((isUser: false, text: reply));
      _sending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 12,
          left: 16,
          right: 16,
          top: 4,
        ),
        child: SizedBox(
          height: 480,
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.purpleAccent,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AI Study Assistant',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickPrompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) => ActionChip(
                    label: Text(
                      _quickPrompts[idx],
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: _sending
                        ? null
                        : () => _send(_quickPrompts[idx]),
                  ),
                ),
              ),
              const Divider(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _messages.length + (_sending ? 1 : 0),
                  itemBuilder: (_, idx) {
                    if (_sending && idx == _messages.length) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    final m = _messages[idx];
                    return Align(
                      alignment: m.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 300),
                        decoration: BoxDecoration(
                          color: m.isUser
                              ? Theme.of(context).colorScheme.primary
                                    .withValues(alpha: 0.14)
                              : Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Theme.of(context).dividerColor
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          m.text,
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Ask a study question...',
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _sending ? null : () => _send(),
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
