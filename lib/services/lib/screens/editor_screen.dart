import 'package:flutter/material.dart';
import '../models/cv_data.dart';

class EditorScreen extends StatefulWidget {
  final CvData cvData;
  final ValueChanged<CvData> onChanged;

  const EditorScreen({
    super.key,
    required this.cvData,
    required this.onChanged,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _summaryCtrl;
  final TextEditingController _skillInputCtrl = TextEditingController();
  final TextEditingController _certInputCtrl = TextEditingController();
  final TextEditingController _langInputCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initControllers(widget.cvData);
  }

  @override
  void didUpdateWidget(covariant EditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cvData != widget.cvData &&
        _nameCtrl.text != widget.cvData.fullName) {
      _syncControllers(widget.cvData);
    }
  }

  void _initControllers(CvData d) {
    _nameCtrl = TextEditingController(text: d.fullName);
    _titleCtrl = TextEditingController(text: d.jobTitle);
    _phoneCtrl = TextEditingController(text: d.phone);
    _emailCtrl = TextEditingController(text: d.email);
    _locationCtrl = TextEditingController(text: d.location);
    _summaryCtrl = TextEditingController(text: d.summary);
  }

  void _syncControllers(CvData d) {
    _nameCtrl.text = d.fullName;
    _titleCtrl.text = d.jobTitle;
    _phoneCtrl.text = d.phone;
    _emailCtrl.text = d.email;
    _locationCtrl.text = d.location;
    _summaryCtrl.text = d.summary;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _locationCtrl.dispose();
    _summaryCtrl.dispose();
    _skillInputCtrl.dispose();
    _certInputCtrl.dispose();
    _langInputCtrl.dispose();
    super.dispose();
  }

  void _emitBasicFields() {
    widget.onChanged(
      widget.cvData.copyWith(
        fullName: _nameCtrl.text,
        jobTitle: _titleCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        location: _locationCtrl.text,
        summary: _summaryCtrl.text,
      ),
    );
  }

  Future<void> _openExperienceDialog([WorkExperience? existing]) async {
    final roleCtrl = TextEditingController(text: existing?.role ?? '');
    final companyCtrl = TextEditingController(text: existing?.company ?? '');
    final locCtrl = TextEditingController(text: existing?.location ?? '');
    final periodCtrl = TextEditingController(text: existing?.period ?? '');
    final bulletsCtrl = TextEditingController(
      text: existing != null ? existing.highlights.join('\n') : '',
    );

    final result = await showModalBottomSheet<WorkExperience>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Work Experience' : 'Edit Work Experience',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Job Title (e.g. Accounts Executive)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: companyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Company Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: locCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: periodCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Period (e.g. 2024 - Present)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bulletsCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Key Responsibilities (one per line)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (roleCtrl.text.trim().isEmpty) return;
                    final lines = bulletsCtrl.text
                        .split('\n')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();
                    Navigator.pop(
                      ctx,
                      WorkExperience(
                        id: existing?.id ??
                            DateTime.now().millisecondsSinceEpoch.toString(),
                        role: roleCtrl.text.trim(),
                        company: companyCtrl.text.trim(),
                        location: locCtrl.text.trim(),
                        period: periodCtrl.text.trim(),
                        highlights: lines,
                      ),
                    );
                  },
                  child: const Text('Save Experience'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      final list = List<WorkExperience>.from(widget.cvData.experiences);
      final idx = list.indexWhere((e) => e.id == result.id);
      if (idx >= 0) {
        list[idx] = result;
      } else {
        list.insert(0, result);
      }
      widget.onChanged(widget.cvData.copyWith(experiences: list));
    }
  }

  Future<void> _openEducationDialog([EducationItem? existing]) async {
    final degreeCtrl = TextEditingController(text: existing?.degree ?? '');
    final instCtrl = TextEditingController(text: existing?.institution ?? '');
    final yearCtrl = TextEditingController(text: existing?.year ?? '');

    final result = await showModalBottomSheet<EducationItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? 'Add Education' : 'Edit Education',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: degreeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Degree / Qualification',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instCtrl,
                decoration: const InputDecoration(
                  labelText: 'Institution / University',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: yearCtrl,
                decoration: const InputDecoration(
                  labelText: 'Completion Year',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (degreeCtrl.text.trim().isEmpty) return;
                  Navigator.pop(
                    ctx,
                    EducationItem(
                      id: existing?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      degree: degreeCtrl.text.trim(),
                      institution: instCtrl.text.trim(),
                      year: yearCtrl.text.trim(),
                    ),
                  );
                },
                child: const Text('Save Education'),
              ),
            ],
          ),
        );
      },
    );

    if (result != null) {
      final list = List<EducationItem>.from(widget.cvData.education);
      final idx = list.indexWhere((e) => e.id == result.id);
      if (idx >= 0) {
        list[idx] = result;
      } else {
        list.add(result);
      }
      widget.onChanged(widget.cvData.copyWith(education: list));
    }
  }

  void _addChipItem({
    required TextEditingController controller,
    required List<String> currentList,
    required ValueChanged<List<String>> onUpdate,
  }) {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    if (!currentList.contains(text)) {
      onUpdate([...currentList, text]);
    }
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'Personal Details',
          icon: Icons.person_outline,
          initiallyExpanded: true,
          children: [
            TextField(
              controller: _nameCtrl,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleCtrl,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'Target Job Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _locationCtrl,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'City, Country',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Professional Summary',
          icon: Icons.description_outlined,
          children: [
            TextField(
              controller: _summaryCtrl,
              maxLines: 4,
              onChanged: (_) => _emitBasicFields(),
              decoration: const InputDecoration(
                labelText: 'Brief career overview & strengths',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Work Experience (${widget.cvData.experiences.length})',
          icon: Icons.work_outline,
          children: [
            ...widget.cvData.experiences.map(
              (exp) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(exp.role, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${exp.company} • ${exp.period}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openExperienceDialog(exp),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          final updated = widget.cvData.experiences
                              .where((e) => e.id != exp.id)
                              .toList();
                          widget.onChanged(widget.cvData.copyWith(experiences: updated));
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _openExperienceDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Work Experience'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Education (${widget.cvData.education.length})',
          icon: Icons.school_outlined,
          children: [
            ...widget.cvData.education.map(
              (edu) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${edu.institution} • ${edu.year}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openEducationDialog(edu),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          final updated = widget.cvData.education
                              .where((e) => e.id != edu.id)
                              .toList();
                          widget.onChanged(widget.cvData.copyWith(education: updated));
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _openEducationDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Education'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Skills, Certifications & Languages',
          icon: Icons.star_outline,
          children: [
            _ChipEditor(
              label: 'Add Skill (e.g. Tally Prime)',
              controller: _skillInputCtrl,
              items: widget.cvData.skills,
              onAdd: () => _addChipItem(
                controller: _skillInputCtrl,
                currentList: widget.cvData.skills,
                onUpdate: (list) => widget.onChanged(widget.cvData.copyWith(skills: list)),
              ),
              onRemove: (item) {
                widget.onChanged(
                  widget.cvData.copyWith(
                    skills: widget.cvData.skills.where((e) => e != item).toList(),
                  ),
                );
              },
            ),
            const Divider(height: 24),
            _ChipEditor(
              label: 'Add Certification',
              controller: _certInputCtrl,
              items: widget.cvData.certifications,
              onAdd: () => _addChipItem(
                controller: _certInputCtrl,
                currentList: widget.cvData.certifications,
                onUpdate: (list) =>
                    widget.onChanged(widget.cvData.copyWith(certifications: list)),
              ),
              onRemove: (item) {
                widget.onChanged(
                  widget.cvData.copyWith(
                    certifications:
                        widget.cvData.certifications.where((e) => e != item).toList(),
                  ),
                );
              },
            ),
            const Divider(height: 24),
            _ChipEditor(
              label: 'Add Language (e.g. English)',
              controller: _langInputCtrl,
              items: widget.cvData.languages,
              onAdd: () => _addChipItem(
                controller: _langInputCtrl,
                currentList: widget.cvData.languages,
                onUpdate: (list) =>
                    widget.onChanged(widget.cvData.copyWith(languages: list)),
              ),
              onRemove: (item) {
                widget.onChanged(
                  widget.cvData.copyWith(
                    languages: widget.cvData.languages.where((e) => e != item).toList(),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool initiallyExpanded;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    this.initiallyExpanded = false,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: children,
      ),
    );
  }
}

class _ChipEditor extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final List<String> items;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  const _ChipEditor({
    required this.label,
    required this.controller,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onSubmitted: (_) => onAdd(),
                decoration: InputDecoration(
                  labelText: label,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: onAdd,
              child: const Text('Add'),
            ),
          ],
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: items
                .map(
                  (item) => InputChip(
                    label: Text(item),
                    onDeleted: () => onRemove(item),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
