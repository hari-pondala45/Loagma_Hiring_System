import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/job_provider.dart';
import '../services/web_file_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/status_badge.dart';

class CandidateDetailsScreen extends StatefulWidget {
  final String applicationId;
  final VoidCallback onBack;

  const CandidateDetailsScreen({
    super.key,
    required this.applicationId,
    required this.onBack,
  });

  @override
  State<CandidateDetailsScreen> createState() => _CandidateDetailsScreenState();
}

class _CandidateDetailsScreenState extends State<CandidateDetailsScreen> {
  final _noteCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _noteFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ApplicationProvider>()
          .fetchApplicationDetail(widget.applicationId);
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmStageChange(
    Application application,
    String targetStage,
  ) async {
    if (application.status == targetStage) return;

    final transitionNoteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Update Hiring Stage'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Move ${application.applicant.name} from "${application.status}" to "$targetStage"?',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: transitionNoteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Transition note (optional)',
                  hintText: 'Add context for this stage change...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Stage'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      transitionNoteCtrl.dispose();
      return;
    }

    final noteText = transitionNoteCtrl.text.trim();
    transitionNoteCtrl.dispose();

    try {
      final appProvider = context.read<ApplicationProvider>();
      final dashProvider = context.read<DashboardProvider>();

      await appProvider.updateApplicationStatus(
        applicationId: application.id,
        status: targetStage,
        note: noteText,
      );
      await dashProvider.loadDashboard(silent: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Moved candidate to "$targetStage".'),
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
    }
  }

  Future<void> _submitNote(Application application) async {
    if (!_noteFormKey.currentState!.validate()) return;

    try {
      await context.read<ApplicationProvider>().addInternalNote(
            applicationId: application.id,
            content: _noteCtrl.text.trim(),
          );
      _noteCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Internal note saved.'),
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
    }
  }

  Future<void> _addTag(Application application) async {
    final tag = _tagCtrl.text.trim();
    if (tag.isEmpty) return;

    final updated = List<String>.from(application.tags);
    if (!updated.any((t) => t.toLowerCase() == tag.toLowerCase())) {
      updated.add(tag);
      try {
        await context.read<ApplicationProvider>().updateTags(
              applicationId: application.id,
              tags: updated,
            );
        _tagCtrl.clear();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _removeTag(Application application, String tag) async {
    final updated = application.tags.where((t) => t != tag).toList();
    try {
      await context.read<ApplicationProvider>().updateTags(
            applicationId: application.id,
            tags: updated,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _confirmDeleteApplication(Application application) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Application'),
        content: Text(
          'Permanently delete ${application.applicant.name}\'s application for ${application.job.title}? This removes its resume, notes, and history.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final appProvider = context.read<ApplicationProvider>();
      final dashProvider = context.read<DashboardProvider>();
      final jobProvider = context.read<JobProvider>();

      await appProvider.deleteApplication(application.id);
      await Future.wait([
        dashProvider.loadDashboard(silent: true),
        jobProvider.fetchJobs(silent: true),
      ]);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application deleted.'),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onBack();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _openPdfPreviewDialog(Application application, String previewUrl) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 900,
          height: 680,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded,
                        color: AppColors.danger),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            application.resumeOriginalName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            application.formattedResumeSize,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => WebFileHelper.openInNewTab(previewUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open Tab'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: WebFileHelper.buildPdfIframePreview(
                  url: previewUrl,
                  viewId: application.id,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ApplicationProvider>();

    if (provider.isLoadingDetail &&
        provider.selectedApplication?.id != widget.applicationId) {
      return const LoadingIndicator(message: 'Loading candidate profile...');
    }

    if (provider.detailError != null &&
        provider.selectedApplication?.id != widget.applicationId) {
      return ErrorState(
        title: 'Could Not Load Candidate',
        message: provider.detailError!,
        onRetry: () => provider.fetchApplicationDetail(widget.applicationId),
      );
    }

    final application = provider.selectedApplication;
    if (application == null) {
      return EmptyState(
        icon: Icons.person_off_outlined,
        title: 'Application Not Found',
        message: 'This application may have been removed.',
        actionLabel: 'Back to Applications',
        onAction: widget.onBack,
      );
    }

    final dateFmt = DateFormat('MMM d, yyyy · h:mm a');
    final previewUrl = provider.getResumePreviewUrl(application.id);
    final downloadUrl = provider.getResumeDownloadUrl(application.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: const Text('Back to Applications'),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: provider.isMutating
                    ? null
                    : () => _confirmDeleteApplication(application),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: Color(0xFFFECACA)),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Candidate Summary Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 720;
                  final profileInfo = Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          application.applicant.name.isNotEmpty
                              ? application.applicant.name[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  application.applicant.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                StatusBadge(status: application.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Applied for ${application.job.title} · ${application.job.department} (${application.job.location})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 18,
                              runSpacing: 8,
                              children: [
                                _InfoChip(
                                  icon: Icons.email_outlined,
                                  text: application.applicant.email,
                                ),
                                _InfoChip(
                                  icon: Icons.phone_outlined,
                                  text: application.applicant.phone,
                                ),
                                _InfoChip(
                                  icon: Icons.calendar_today_outlined,
                                  text:
                                      'Submitted ${dateFmt.format(application.createdAt.toLocal())}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  if (isCompact) return profileInfo;
                  return profileInfo;
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Hiring Pipeline Card (Job-specific stages)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hiring Pipeline',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Stages configured specifically for this job role. Select a stage to transition the candidate.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (provider.isMutating)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: application.job.stages.map((stage) {
                      final isCurrent = stage == application.status;
                      final palette = StatusPalette.forStatus(stage);

                      return InkWell(
                        onTap: (isCurrent || provider.isMutating)
                            ? null
                            : () => _confirmStageChange(application, stage),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? palette.foreground
                                : AppColors.canvas,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isCurrent
                                  ? palette.foreground
                                  : AppColors.borderStrong,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isCurrent
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color: isCurrent
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                stage,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isCurrent
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Main Two-Column Detail Area
          LayoutBuilder(
            builder: (context, constraints) {
              final leftColumn = Column(
                children: [
                  _buildResumeCard(application, previewUrl, downloadUrl),
                  const SizedBox(height: 16),
                  _buildCoverLetterCard(application),
                  const SizedBox(height: 16),
                  _buildTagsCard(application, provider.isMutating),
                ],
              );

              final rightColumn = Column(
                children: [
                  _buildNotesCard(application, provider.isMutating, dateFmt),
                  const SizedBox(height: 16),
                  _buildHistoryCard(application, dateFmt),
                ],
              );

              if (constraints.maxWidth >= 960) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: leftColumn),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: rightColumn),
                  ],
                );
              }

              return Column(
                children: [
                  leftColumn,
                  const SizedBox(height: 16),
                  rightColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResumeCard(
    Application application,
    String previewUrl,
    String downloadUrl,
  ) {
    final hasFile = application.resumeFileName.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resume & Attachments',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            if (!hasFile)
              const Text(
                'Resume file metadata is unavailable for this application.',
                style: TextStyle(color: AppColors.danger, fontSize: 13),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: application.isPdf
                            ? AppColors.dangerSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        application.isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.description_rounded,
                        color: application.isPdf
                            ? AppColors.danger
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            application.resumeOriginalName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${application.isPdf ? 'PDF Document' : 'Word Document'} · ${application.formattedResumeSize}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (application.isPdf)
                    ElevatedButton.icon(
                      onPressed: () =>
                          _openPdfPreviewDialog(application, previewUrl),
                      icon: const Icon(Icons.visibility_outlined, size: 17),
                      label: const Text('Preview PDF'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => WebFileHelper.triggerDownload(
                      downloadUrl,
                      application.resumeOriginalName,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('Download Resume'),
                  ),
                ],
              ),
              if (!application.isPdf) ...[
                const SizedBox(height: 10),
                const Text(
                  'Native browser preview is only available for PDF files. Use Download Resume to view DOC/DOCX files.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCoverLetterCard(Application application) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cover Letter',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (application.coverLetter.trim().isEmpty)
              const Text(
                'No cover letter was submitted by this candidate.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: SelectableText(
                  application.coverLetter,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsCard(Application application, bool isMutating) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Application Tags',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Label candidates by skill, priority, or source for quick filtering.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            if (application.tags.isEmpty)
              const Text(
                'No tags yet.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: application.tags.map((tag) {
                  return Chip(
                    label: Text(tag, style: const TextStyle(fontSize: 12.5)),
                    deleteIcon: const Icon(Icons.close_rounded, size: 15),
                    onDeleted:
                        isMutating ? null : () => _removeTag(application, tag),
                    backgroundColor: AppColors.primarySoft,
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                  );
                }).toList(),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagCtrl,
                    onSubmitted: (_) => _addTag(application),
                    decoration: const InputDecoration(
                      hintText: 'Add tag (e.g., Fast-Track)...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: isMutating ? null : () => _addTag(application),
                  child: const Text('Add'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard(
    Application application,
    bool isMutating,
    DateFormat dateFmt,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Internal Team Notes',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Private',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Form(
              key: _noteFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextFormField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText:
                          'Write interview feedback or screening notes (only visible to the hiring team)...',
                    ),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Please enter a note before saving.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed:
                        isMutating ? null : () => _submitNote(application),
                    icon: const Icon(Icons.add_comment_outlined, size: 16),
                    label: const Text('Add Note'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            if (application.notes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No internal notes added yet.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: application.notes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final note = application.notes[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${note.authorName} · ${note.authorRole}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              dateFmt.format(note.createdAt.toLocal()),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          note.content,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(Application application, DateFormat dateFmt) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stage History Timeline',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            if (application.history.isEmpty)
              const Text(
                'No stage changes recorded yet.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: application.history.length,
                itemBuilder: (context, index) {
                  final entry = application.history[index];
                  final isLast = index == application.history.length - 1;
                  final palette = StatusPalette.forStatus(entry.toStatus);

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          child: Column(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(top: 4),
                                decoration: BoxDecoration(
                                  color: palette.foreground,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: AppColors.border,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (entry.fromStatus != null) ...[
                                      Text(
                                        entry.fromStatus!,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 13,
                                        color: AppColors.textMuted,
                                      ),
                                    ],
                                    Text(
                                      entry.toStatus,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: palette.foreground,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'By ${entry.changedByName} · ${dateFmt.format(entry.createdAt.toLocal())}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                if (entry.note.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    entry.note,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
