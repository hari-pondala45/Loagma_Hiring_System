import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/job.dart';
import '../providers/dashboard_provider.dart';
import '../providers/job_provider.dart';
import '../theme/app_theme.dart';

class JobFormDialog extends StatefulWidget {
  final Job? existingJob;

  const JobFormDialog({
    super.key,
    this.existingJob,
  });

  @override
  State<JobFormDialog> createState() => _JobFormDialogState();
}

class _JobFormDialogState extends State<JobFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _departmentCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _descriptionCtrl;
  final _newStageCtrl = TextEditingController();

  late String _employmentType;
  late bool _isActive;
  late List<String> _stages;
  bool _saving = false;

  static const _employmentTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Internship',
  ];

  @override
  void initState() {
    super.initState();
    final job = widget.existingJob;
    _titleCtrl = TextEditingController(text: job?.title ?? '');
    _departmentCtrl = TextEditingController(text: job?.department ?? '');
    _locationCtrl = TextEditingController(text: job?.location ?? 'Remote');
    _descriptionCtrl = TextEditingController(text: job?.description ?? '');
    _employmentType = job?.employmentType ?? 'Full-time';
    _isActive = job?.isActive ?? true;
    _stages = List<String>.from(
      job?.stages ??
          const [
            'Applied',
            'Reviewing',
            'Shortlisted',
            'Interview',
            'Hired',
            'Rejected',
          ],
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _departmentCtrl.dispose();
    _locationCtrl.dispose();
    _descriptionCtrl.dispose();
    _newStageCtrl.dispose();
    super.dispose();
  }

  void _addStage() {
    final stage = _newStageCtrl.text.trim();
    if (stage.isEmpty) return;
    final duplicate =
        _stages.any((s) => s.toLowerCase() == stage.toLowerCase());
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stage "$stage" already exists.')),
      );
      return;
    }
    setState(() {
      _stages.add(stage);
      _newStageCtrl.clear();
    });
  }

  void _moveStage(int index, int delta) {
    final newIndex = index + delta;
    if (newIndex < 0 || newIndex >= _stages.length) return;
    setState(() {
      final item = _stages.removeAt(index);
      _stages.insert(newIndex, item);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_stages.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please configure at least 2 hiring stages.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final jobProvider = context.read<JobProvider>();
      final dashProvider = context.read<DashboardProvider>();

      if (widget.existingJob == null) {
        await jobProvider.createJob(
          title: _titleCtrl.text.trim(),
          department: _departmentCtrl.text.trim().isEmpty
              ? 'General'
              : _departmentCtrl.text.trim(),
          description: _descriptionCtrl.text.trim(),
          employmentType: _employmentType,
          location: _locationCtrl.text.trim().isEmpty
              ? 'Remote'
              : _locationCtrl.text.trim(),
          isActive: _isActive,
          stages: _stages,
        );
      } else {
        await jobProvider.updateJob(
          id: widget.existingJob!.id,
          title: _titleCtrl.text.trim(),
          department: _departmentCtrl.text.trim().isEmpty
              ? 'General'
              : _departmentCtrl.text.trim(),
          description: _descriptionCtrl.text.trim(),
          employmentType: _employmentType,
          location: _locationCtrl.text.trim().isEmpty
              ? 'Remote'
              : _locationCtrl.text.trim(),
          isActive: _isActive,
          stages: _stages,
        );
      }

      await dashProvider.loadDashboard(silent: true);

      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingJob == null
                ? 'Job role created successfully!'
                : 'Job role updated successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingJob != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEdit ? 'Edit Job Position' : 'Create New Job Role',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed:
                            _saving ? null : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Job Title *',
                      hintText: 'e.g., Senior Backend Engineer',
                    ),
                    validator: (val) => val == null || val.trim().length < 2
                        ? 'Job title must be at least 2 characters'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _departmentCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                            hintText: 'Engineering / Growth / Design',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _employmentType,
                          decoration: const InputDecoration(
                            labelText: 'Employment Type',
                          ),
                          items: _employmentTypes
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _employmentType = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _locationCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Location',
                            hintText: 'Bengaluru / Remote',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          title: const Text(
                            'Active Role',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          value: _isActive,
                          onChanged: (val) => setState(() => _isActive = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Role Description',
                      hintText: 'Responsibilities and requirements summary...',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Hiring Pipeline Stages (Role-Specific)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Customize stage order or add role-specific rounds (e.g., Portfolio Review, Sales Pitch).',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newStageCtrl,
                          onSubmitted: (_) => _addStage(),
                          decoration: const InputDecoration(
                            hintText: 'Add stage (e.g., Technical Round)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _addStage,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Stage'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(_stages.length, (index) {
                        final stage = _stages[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderStrong),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${index + 1}. $stage',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: index > 0
                                    ? () => _moveStage(index, -1)
                                    : null,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 13,
                                  color: index > 0
                                      ? AppColors.textSecondary
                                      : AppColors.borderStrong,
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: index < _stages.length - 1
                                    ? () => _moveStage(index, 1)
                                    : null,
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 13,
                                  color: index < _stages.length - 1
                                      ? AppColors.textSecondary
                                      : AppColors.borderStrong,
                                ),
                              ),
                              if (_stages.length > 2) ...[
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () {
                                    setState(() => _stages.removeAt(index));
                                  },
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed:
                            _saving ? null : () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: Text(
                          _saving
                              ? 'Saving...'
                              : (isEdit ? 'Save Changes' : 'Create Job'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
