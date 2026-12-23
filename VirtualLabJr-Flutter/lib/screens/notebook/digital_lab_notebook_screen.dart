import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/notebook_entry.dart';
import '../../state/app_state.dart';

class DigitalLabNotebookScreen extends StatelessWidget {
  const DigitalLabNotebookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Lab Notebook')),
      body: const DigitalLabNotebookBody(),
    );
  }
}

class DigitalLabNotebookBody extends StatefulWidget {
  const DigitalLabNotebookBody({super.key});

  @override
  State<DigitalLabNotebookBody> createState() => _DigitalLabNotebookBodyState();
}

class _DigitalLabNotebookBodyState extends State<DigitalLabNotebookBody> {
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  String _category = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({NotebookEntry? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.experimentName ?? '');
    final obsCtrl = TextEditingController(text: existing?.observation ?? '');
    final concCtrl = TextEditingController(text: existing?.conclusion ?? '');
    String cat = existing?.category ?? 'general';
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              existing == null ? 'New Lab Observation' : 'Edit Lab Entry',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Experiment Name *',
                          hintText: 'e.g., Electrical Circuit Simulator',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter experiment name.' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: cat,
                        decoration: const InputDecoration(labelText: 'Subject Category'),
                        items: const [
                          DropdownMenuItem(value: 'circuit', child: Text('⚡ Electrical Circuit')),
                          DropdownMenuItem(value: 'chemistry', child: Text('🧪 Chemistry')),
                          DropdownMenuItem(value: 'plant', child: Text('🌱 Plant Growth')),
                          DropdownMenuItem(value: 'general', child: Text('🔬 General Science')),
                        ],
                        onChanged: (v) {
                          if (v != null) setSheetState(() => cat = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: obsCtrl,
                        minLines: 2,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Observations *',
                          hintText: 'What did you change and observe?',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your observations.' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: concCtrl,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Conclusions *',
                          hintText: 'What did this experiment teach you?',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your conclusion.' : null,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            Navigator.pop(ctx, true);
                          },
                          child: Text(existing == null ? 'Save Observation' : 'Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      final now = DateTime.now();
      final state = context.read<AppState>();
      if (existing == null) {
        await state.addNotebookEntry(
          NotebookEntry(
            id: 'note_${now.millisecondsSinceEpoch}',
            experimentName: nameCtrl.text.trim(),
            category: cat,
            observation: obsCtrl.text.trim(),
            conclusion: concCtrl.text.trim(),
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        await state.updateNotebookEntry(
          existing.copyWith(
            experimentName: nameCtrl.text.trim(),
            category: cat,
            observation: obsCtrl.text.trim(),
            conclusion: concCtrl.text.trim(),
            updatedAt: now,
          ),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Saved offline!' : 'Observation updated!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    }

    nameCtrl.dispose();
    obsCtrl.dispose();
    concCtrl.dispose();
  }

  Future<void> _confirmDelete(NotebookEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Lab Note?'),
        content: Text('Remove "${entry.experimentName}" from this device?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await context.read<AppState>().deleteNotebookEntry(entry.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note deleted.')));
      }
    }
  }

  Future<void> _exportJson() async {
    final state = context.read<AppState>();
    if (state.notebookEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No notes to export yet.')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: state.exportNotesJson()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied ${state.notebookEntries.length} note(s) as JSON to clipboard!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  Color _catColor(String cat) {
    switch (cat) {
      case 'circuit':
        return AppTheme.primaryBlue;
      case 'chemistry':
        return AppTheme.primaryPurple;
      case 'plant':
        return AppTheme.successGreen;
      default:
        return AppTheme.accentCyan;
    }
  }

  String _catLabel(String cat) {
    switch (cat) {
      case 'circuit':
        return '⚡ Circuit';
      case 'chemistry':
        return '🧪 Chemistry';
      case 'plant':
        return '🌱 Plant';
      default:
        return '🔬 General';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.notebookEntries;
    final q = _search.trim().toLowerCase();
    final filtered = all.where((n) {
      if (_category != 'all' && n.category != _category) return false;
      if (q.isEmpty) return true;
      return n.experimentName.toLowerCase().contains(q) ||
          n.observation.toLowerCase().contains(q) ||
          n.conclusion.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Entry'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Digital Lab Notebook',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '${all.length} record(s) stored offline on device',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _exportJson,
                      icon: const Icon(Icons.copy_all_rounded, size: 18),
                      label: const Text('Export'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search experiments, observations...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _search = '');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ('all', 'All (${all.length})'),
                    ('circuit', '⚡ Circuit'),
                    ('chemistry', '🧪 Chemistry'),
                    ('plant', '🌱 Plant'),
                    ('general', '🔬 General'),
                  ].map((item) {
                    return ChoiceChip(
                      label: Text(item.$2),
                      selected: _category == item.$1,
                      onSelected: (_) => setState(() => _category = item.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Column(
                          children: [
                            const Text('📓', style: TextStyle(fontSize: 40)),
                            const SizedBox(height: 8),
                            Text(
                              all.isEmpty ? 'Your Notebook is Empty' : 'No Matching Notes',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              all.isEmpty
                                  ? 'Record observations and conclusions — saved offline even after closing the app.'
                                  : 'Try a different keyword or filter.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...filtered.map((note) {
                    final color = _catColor(note.category);
                    return Card(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border(left: BorderSide(color: color, width: 4)),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _catLabel(note.category),
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${note.updatedAt.day}/${note.updatedAt.month}/${note.updatedAt.year}',
                                  style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(note.experimentName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            Text('Observation: ${note.observation}', style: const TextStyle(fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              'Conclusion: ${note.conclusion}',
                              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _openEditor(existing: note),
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Edit'),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.dangerRed),
                                  onPressed: () => _confirmDelete(note),
                                  icon: const Icon(Icons.delete_outline, size: 16),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
