import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notebook_entry.dart';
import '../../state/app_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_title.dart';

class DigitalLabNotebookScreen extends StatefulWidget {
  final bool embedded;
  const DigitalLabNotebookScreen({super.key, this.embedded = false});

  @override
  State<DigitalLabNotebookScreen> createState() => _DigitalLabNotebookScreenState();
}

class _DigitalLabNotebookScreenState extends State<DigitalLabNotebookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _experimentController = TextEditingController();
  final _observationController = TextEditingController();
  final _conclusionController = TextEditingController();
  final _searchController = TextEditingController();
  String? _editingId;
  bool _prefilledFromArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilledFromArgs && !widget.embedded) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String && arg.isNotEmpty) {
        _experimentController.text = arg;
        _prefilledFromArgs = true;
      }
    }
  }

  @override
  void dispose() {
    _experimentController.dispose();
    _observationController.dispose();
    _conclusionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _experimentController.clear();
      _observationController.clear();
      _conclusionController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final now = DateTime.now();

    if (_editingId == null) {
      final entry = NotebookEntry(
        id: now.microsecondsSinceEpoch.toString(),
        experimentName: _experimentController.text.trim(),
        observation: _observationController.text.trim(),
        conclusion: _conclusionController.text.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await state.addNotebookEntry(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Observation saved locally on your device!')),
        );
      }
    } else {
      final existing = state.notebookEntries.firstWhere(
        (e) => e.id == _editingId,
        orElse: () => NotebookEntry(
          id: _editingId!,
          experimentName: _experimentController.text.trim(),
          observation: _observationController.text.trim(),
          conclusion: _conclusionController.text.trim(),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await state.updateNotebookEntry(
        existing.copyWith(
          experimentName: _experimentController.text.trim(),
          observation: _observationController.text.trim(),
          conclusion: _conclusionController.text.trim(),
          updatedAt: now,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Observation updated.')),
        );
      }
    }
    _clearForm();
    if (mounted) FocusScope.of(context).unfocus();
  }

  void _startEdit(NotebookEntry entry) {
    setState(() {
      _editingId = entry.id;
      _experimentController.text = entry.experimentName;
      _observationController.text = entry.observation;
      _conclusionController.text = entry.conclusion;
    });
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete observation?'),
        content: const Text('This record will be permanently removed from your notebook.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<AppState>().deleteNotebookEntry(id);
    if (_editingId == id) _clearForm();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Observation deleted.')),
      );
    }
  }

  void _viewEntry(NotebookEntry entry) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.experimentName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Updated: ${_formatDate(entry.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Text('Observation', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(entry.observation),
              const SizedBox(height: 12),
              Text('Conclusion', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(entry.conclusion),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startEdit(entry);
            },
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final allEntries = context.watch<AppState>().notebookEntries;
    final query = _searchController.text.trim().toLowerCase();
    final entries = query.isEmpty
        ? allEntries
        : allEntries.where((e) {
            return e.experimentName.toLowerCase().contains(query) ||
                e.observation.toLowerCase().contains(query) ||
                e.conclusion.toLowerCase().contains(query);
          }).toList();

    final body = ResponsiveBody(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(
            title: 'Digital Lab Notebook',
            subtitle: 'Record experiment names, observations, and conclusions offline.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _editingId == null ? Icons.post_add_rounded : Icons.edit_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _editingId == null ? 'New Observation' : 'Edit Observation',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _experimentController,
                      decoration: const InputDecoration(
                        labelText: 'Experiment name',
                        hintText: 'e.g. Vinegar + Baking Soda',
                        prefixIcon: Icon(Icons.science_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Please enter an experiment name.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _observationController,
                      decoration: const InputDecoration(
                        labelText: 'What did you observe?',
                        hintText: 'Describe colors, bubbles, light, or growth...',
                        prefixIcon: Icon(Icons.visibility_outlined),
                        alignLabelWithHint: true,
                      ),
                      minLines: 3,
                      maxLines: 5,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Please enter your observation.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _conclusionController,
                      decoration: const InputDecoration(
                        labelText: 'Conclusion / What I learned',
                        hintText: 'Write the science idea behind what happened...',
                        prefixIcon: Icon(Icons.lightbulb_outline),
                        alignLabelWithHint: true,
                      ),
                      minLines: 2,
                      maxLines: 4,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Please enter a conclusion.' : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _save,
                            icon: Icon(_editingId == null ? Icons.save_rounded : Icons.check_rounded),
                            label: Text(_editingId == null ? 'Save Observation' : 'Update Observation'),
                          ),
                        ),
                        if (_editingId != null) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(onPressed: _clearForm, child: const Text('Cancel')),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saved Notes (${allEntries.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (allEntries.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search saved notes...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 8),
          if (entries.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      allEntries.isEmpty
                          ? 'No notes yet. Complete an experiment and record your observations above!'
                          : 'No notes match "$query".',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...entries.map(
              (entry) => Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _viewEntry(entry),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.experimentName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            IconButton(
                              tooltip: 'View',
                              onPressed: () => _viewEntry(entry),
                              icon: const Icon(Icons.open_in_new_rounded, size: 20),
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => _startEdit(entry),
                              icon: const Icon(Icons.edit_outlined, size: 20),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => _delete(entry.id),
                              icon: const Icon(Icons.delete_outline, size: 20),
                            ),
                          ],
                        ),
                        Text(
                          'Updated: ${_formatDate(entry.updatedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Text('Observation', style: Theme.of(context).textTheme.labelLarge),
                        Text(
                          entry.observation,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text('Conclusion', style: Theme.of(context).textTheme.labelLarge),
                        Text(
                          entry.conclusion,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );

    if (widget.embedded) return SafeArea(child: body);
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Lab Notebook')),
      body: SafeArea(child: body),
    );
  }
}
