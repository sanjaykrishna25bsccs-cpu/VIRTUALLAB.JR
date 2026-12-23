import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';

class StudentProfileDialog extends StatefulWidget {
  const StudentProfileDialog({super.key, this.isWelcome = false});

  final bool isWelcome;

  static Future<void> show(BuildContext context, {bool isWelcome = false}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: !isWelcome,
      builder: (_) => StudentProfileDialog(isWelcome: isWelcome),
    );
  }

  @override
  State<StudentProfileDialog> createState() => _StudentProfileDialogState();
}

class _StudentProfileDialogState extends State<StudentProfileDialog> {
  static const List<String> _avatars = ['🧪', '🧑‍🔬', '🚀', '⚡', '🌱', '🔭', '🧬', '🤖'];
  static const List<String> _grades = [
    'Grade 4',
    'Grade 5',
    'Grade 6',
    'Grade 7',
    'Grade 8',
    'Grade 9',
    'Grade 10',
  ];

  late final TextEditingController _nameController;
  late String _grade;
  late String _avatar;
  String? _error;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _nameController = TextEditingController(
      text: widget.isWelcome && !state.isOnboarded ? '' : state.studentName,
    );
    _grade = _grades.contains(state.studentGrade) ? state.studentGrade : 'Grade 7';
    _avatar = _avatars.contains(state.studentAvatar) ? state.studentAvatar : '🧪';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save({bool guest = false}) async {
    final name = guest ? 'Young Scientist' : _nameController.text.trim();
    if (!guest && name.isEmpty) {
      setState(() => _error = 'Please enter your name or tap Continue as Guest.');
      return;
    }
    await context.read<AppState>().updateProfile(
          name: name,
          grade: _grade,
          avatar: _avatar,
        );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isWelcome ? 'Welcome, $name!' : 'Profile saved offline!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isWelcome) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Welcome to VirtualLab Jr.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Safe, interactive science experiments — 100% offline on your Android device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
              ] else ...[
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Edit Student Profile',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _nameController,
                maxLength: 32,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Student Name',
                  hintText: 'e.g., Maya, Arjun, Sam...',
                  errorText: _error,
                  counterText: '',
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _grade,
                decoration: const InputDecoration(
                  labelText: 'Grade / Class',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: _grades
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _grade = v);
                },
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose Lab Avatar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _avatars.map((emoji) {
                  final selected = emoji == _avatar;
                  return InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => setState(() => _avatar = emoji),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? AppTheme.primaryPurple.withValues(alpha: 0.18)
                            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                        border: Border.all(
                          color: selected ? AppTheme.primaryPurple : Colors.transparent,
                          width: 2.2,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _save(),
                  child: Text(widget.isWelcome ? 'Enter My Virtual Lab' : 'Save Profile'),
                ),
              ),
              if (widget.isWelcome) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _save(guest: true),
                    child: const Text('Continue as Guest'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
