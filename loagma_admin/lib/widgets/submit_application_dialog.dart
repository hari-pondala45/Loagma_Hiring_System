import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/job.dart';
import '../providers/application_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/job_provider.dart';
import '../theme/app_theme.dart';

class SubmitApplicationDialog extends StatefulWidget {
  const SubmitApplicationDialog({super.key});

  @override
  State<SubmitApplicationDialog> createState() =>
      _SubmitApplicationDialogState();
}

class _SubmitApplicationDialogState extends State<SubmitApplicationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _coverLetterCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String? _selectedJobId;
  Uint8List? _resumeBytes;
  String? _resumeFileName;
  bool _submitting = false;
  String? _fileError;

  @override
  void initState() {
    super.initState();
    final activeJobs = context.read<JobProvider>().activeJobs;
    if (activeJobs.isNotEmpty) {
      _selectedJobId = activeJobs.first.id;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _coverLetterCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickResume() async {
    setState(() => _fileError = null);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) {
      setState(() => _fileError = 'Could not read selected file bytes.');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      setState(() => _fileError = 'File exceeds 5 MB maximum limit.');
      return;
    }

    setState(() {
      _resumeBytes = file.bytes;
      _resumeFileName = file.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedJobId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an active job position.')),
      );
      return;
    }
    if (_resumeBytes == null || _resumeFileName == null) {
      setState(() => _fileError = 'Please attach a PDF, DOC, or DOCX resume.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final appProvider = context.read<ApplicationProvider>();
      final dashProvider = context.read<DashboardProvider>();
      final jobProvider = context.read<JobProvider>();

      await appProvider.submitApplication(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        jobId: _selectedJobId!,
        coverLetter: _coverLetterCtrl.text.trim(),
        tags: _tagsCtrl.text.trim(),
        resumeBytes: _resumeBytes!,
        resumeFileName: _resumeFileName!,
      );

      await Future.wait([
        dashProvider.loadDashboard(silent: true),
        jobProvider.fetchJobs(silent: true),
      ]);

      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application submitted and stored in MongoDB!'),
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
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Job> activeJobs = context.watch<JobProvider>().activeJobs;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Submit Public Application',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Simulates a candidate submission from the Loagma careers portal.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedJobId,
                    decoration: const InputDecoration(
                      labelText: 'Job Position *',
                    ),
                    items: activeJobs
                        .map(
                          (job) => DropdownMenuItem(
                            value: job.id,
                            child: Text('${job.title} (${job.department})'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedJobId = val),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      hintText: 'e.g., Priya Nair',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length < 2) {
                        return 'Enter candidate full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _emailCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Email *',
                            hintText: 'candidate@example.com',
                          ),
                          validator: (val) {
                            if (val == null || !val.contains('@')) {
                              return 'Enter valid email';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Phone *',
                            hintText: '+91 9810011099',
                          ),
                          validator: (val) {
                            if (val == null || val.trim().length < 7) {
                              return 'Enter valid phone';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _tagsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tags (optional, comma-separated)',
                      hintText: 'e.g., Referral, Backend, Fast-Track',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _coverLetterCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Cover Letter (optional)',
                      hintText: 'Why are you excited about Loagma?',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Resume (PDF, DOC, DOCX · max 5 MB) *',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _submitting ? null : _pickResume,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _fileError != null
                              ? AppColors.danger
                              : AppColors.borderStrong,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.upload_file_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _resumeFileName ??
                                  'Click to choose PDF, DOC, or DOCX file...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: _resumeFileName != null
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontWeight: _resumeFileName != null
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (_resumeFileName != null)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                              size: 18,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (_fileError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _fileError!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 16),
                        label: Text(
                          _submitting ? 'Submitting...' : 'Submit Application',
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
