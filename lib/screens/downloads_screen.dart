import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class DownloadsScreen extends StatefulWidget {
  final AppDataStore store;

  const DownloadsScreen({super.key, required this.store});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  @override
  Widget build(BuildContext context) {
    final files = widget.store.downloads;
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads & Storage')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Local Storage Manager',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${files.length} files • 5.6 MB used',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: files.isEmpty ? 0.0 : 0.22,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: AsyncStateView(
                isEmpty: files.isEmpty,
                emptyTitle: 'No offline downloads',
                emptySubtitle:
                    'Downloaded PDFs, voice lectures, and scans appear here.',
                emptyIcon: Icons.download_done_rounded,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: files.length,
                  itemBuilder: (_, idx) {
                    final f = files[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.cyanAccent.withValues(
                            alpha: 0.12,
                          ),
                          child: const Icon(
                            Icons.insert_drive_file_rounded,
                            color: AppTheme.cyanAccent,
                          ),
                        ),
                        title: Text(
                          f.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${f.type} • ${f.sizeLabel}'),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.roseAccent,
                          ),
                          onPressed: () => setState(() => files.removeAt(idx)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
