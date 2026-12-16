import 'package:flutter/material.dart';

import '../models/study_models.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_view.dart';

class MindMapScreen extends StatefulWidget {
  const MindMapScreen({super.key});

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> {
  bool _expandAll = true;
  int _expansionVersion = 0;

  static const MindMapNodeItem _sampleRoot = MindMapNodeItem(
    title: 'Cellular Respiration',
    notes: 'Metabolic conversion of glucose into ATP',
    children: [
      MindMapNodeItem(
        title: '1. Glycolysis (Cytoplasm)',
        children: [
          MindMapNodeItem(title: 'Glucose -> 2 Pyruvate'),
          MindMapNodeItem(title: 'Net: 2 ATP + 2 NADH'),
        ],
      ),
      MindMapNodeItem(
        title: '2. Citric Acid Cycle',
        children: [
          MindMapNodeItem(title: 'Mitochondrial Matrix'),
          MindMapNodeItem(title: 'Generates NADH, FADH2, CO2'),
        ],
      ),
      MindMapNodeItem(
        title: '3. Oxidative Phosphorylation',
        children: [
          MindMapNodeItem(title: 'Electron Transport Chain'),
          MindMapNodeItem(title: 'ATP Synthase (~30-34 ATP)'),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mind Map'),
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                _expandAll = !_expandAll;
                _expansionVersion++;
              });
            },
            icon: Icon(
              _expandAll
                  ? Icons.unfold_less_rounded
                  : Icons.unfold_more_rounded,
            ),
            label: Text(_expandAll ? 'Collapse' : 'Expand'),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncStateView(
          isEmpty: _sampleRoot.children.isEmpty,
          emptyTitle: 'No mind map nodes',
          emptySubtitle:
              'Generate a mind map from your notes to visualize concepts.',
          emptyIcon: Icons.account_tree_outlined,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_tree_rounded,
                            color: AppTheme.cyanAccent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _sampleRoot.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_sampleRoot.notes != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _sampleRoot.notes!,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ..._sampleRoot.children.map(
                (branch) => Card(
                  key: ValueKey('${branch.title}-$_expansionVersion'),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    initiallyExpanded: _expandAll,
                    leading: const Icon(
                      Icons.circle,
                      size: 10,
                      color: AppTheme.purpleAccent,
                    ),
                    title: Text(
                      branch.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    children: branch.children
                        .map(
                          (leaf) => ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.subdirectory_arrow_right_rounded,
                              size: 18,
                              color: AppTheme.cyanAccent,
                            ),
                            title: Text(leaf.title),
                          ),
                        )
                        .toList(),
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
