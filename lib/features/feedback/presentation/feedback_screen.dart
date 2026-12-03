import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_record_actions.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/pawora_card.dart';

class _FeedbackEntry {
  const _FeedbackEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.details,
    required this.createdAt,
    this.contact = '',
  });

  final String id;
  final String kind;
  final String title;
  final String details;
  final DateTime createdAt;
  final String contact;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'details': details,
    'createdAt': createdAt.toIso8601String(),
    'contact': contact,
  };

  factory _FeedbackEntry.fromJson(Map<String, dynamic> json) => _FeedbackEntry(
    id: json['id'] as String,
    kind: json['kind'] as String? ?? 'Feedback',
    title: json['title'] as String? ?? '',
    details: json['details'] as String? ?? '',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    contact: json['contact'] as String? ?? '',
  );
}

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const _storageKey = 'pawora_feedback_entries';
  static const _kinds = ['Feedback', 'Feature request', 'Bug report'];
  List<_FeedbackEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (!mounted) return;
    setState(() {
      if (raw != null) {
        try {
          _entries = (jsonDecode(raw) as List)
              .map((item) => _FeedbackEntry.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        } catch (_) {
          _entries = [];
        }
      }
      _loading = false;
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }

  Future<void> _createEntry() async {
    final result = await showModalBottomSheet<_FeedbackEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => const _FeedbackForm(),
    );
    if (result == null) return;
    setState(() => _entries.insert(0, result));
    await _persist();
  }

  Future<void> _deleteEntry(_FeedbackEntry entry) async {
    final confirmed = await AppDeleteConfirmation.show(
      context,
      title: 'Delete this submission?',
      message: 'This saved feedback will be removed from this device.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _entries.removeWhere((item) => item.id == entry.id));
    await _persist();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Feedback & feature requests')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _createEntry,
      icon: const Icon(LucideIcons.plus),
      label: const Text('Share an idea'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100),
      children: [
        PaworaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(LucideIcons.messageCircle, color: AppColors.primary, size: 23),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Help make Pawora better', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.text)),
              const SizedBox(height: 5),
              const Text(
                'Share your experience, report a problem or suggest a feature you would like to see.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _createEntry,
                  icon: const Icon(LucideIcons.send, size: 17),
                  label: const Text('Send feedback or request'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your submissions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.text)),
            Text('${_entries.length}', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_loading)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else if (_entries.isEmpty)
          const PaworaCard(
            child: Column(
              children: [
                Icon(LucideIcons.messageCircle, size: 30, color: AppColors.textMuted),
                SizedBox(height: 8),
                Text('Nothing shared yet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
                SizedBox(height: 3),
                Text('Your feedback and feature ideas will appear here.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          )
        else
          ..._entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PaworaCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: Icon(
                      entry.kind == 'Feature request' ? LucideIcons.lightbulb : entry.kind == 'Bug report' ? LucideIcons.bug : LucideIcons.messageCircle,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                        const SizedBox(height: 3),
                        Text(entry.kind, style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 5),
                        Text(entry.details, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.35)),
                        const SizedBox(height: 5),
                        Text('${entry.createdAt.day}/${entry.createdAt.month}/${entry.createdAt.year}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  AppRecordActions(onDelete: () => _deleteEntry(entry)),
                ],
              ),
            ),
          )),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Submissions are saved locally on this device. They are not sent to the Pawora team because online feedback delivery is not connected yet.',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.4),
        ),
      ],
    ),
  );
}

class _FeedbackForm extends StatefulWidget {
  const _FeedbackForm();

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _details = TextEditingController();
  final _contact = TextEditingController();
  static const _kinds = ['Feedback', 'Feature request', 'Bug report'];
  String _kind = 'Feedback';

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _FeedbackEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: _kind,
      title: _title.text.trim(),
      details: _details.text.trim(),
      contact: _contact.text.trim(),
      createdAt: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg),
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share with Pawora', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: AppSpacing.md),
            const Text('What would you like to share?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.text)),
            const SizedBox(height: 6),
            AppSelectField<String>(label: 'Submission type', value: _kind, items: _kinds, itemLabel: (value) => value, onChanged: (value) => setState(() => _kind = value)),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(controller: _title, label: 'Title', hint: 'A short summary', validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null, textCapitalization: TextCapitalization.sentences),
            AppTextField(controller: _details, label: 'Details', hint: 'Tell us more...', maxLines: 4, validator: (value) => value == null || value.trim().length < 8 ? 'Please add a little more detail' : null, textCapitalization: TextCapitalization.sentences),
            AppTextField(controller: _contact, label: 'Email or phone (optional)', hint: 'If you would like a follow-up', keyboardType: TextInputType.emailAddress),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _save, icon: const Icon(LucideIcons.check, size: 18), label: const Text('Save submission'))),
          ],
        ),
      ),
    ),
  );
}
