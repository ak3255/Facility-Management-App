import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/launcher_utils.dart';
import '../../../models/office_bearer.dart';
import '../../../providers/office_bearer_provider.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_error_view.dart';
import 'office_bearer_form_screen.dart';

class OfficeBearersScreen extends StatelessWidget {
  const OfficeBearersScreen({super.key, this.embedded = false});

  final bool embedded;

  Future<void> _openForm(
    BuildContext context, {
    OfficeBearer? bearer,
    OfficeBearerRole? initialRole,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfficeBearerFormScreen(
          existing: bearer,
          initialRole: initialRole,
        ),
      ),
    );
  }

  Future<void> _deleteBearer(BuildContext context, OfficeBearer bearer) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Office Bearer?',
      message:
          'Are you sure you want to delete ${bearer.name} (${bearer.role.label})?',
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<OfficeBearerProvider>().deleteBearer(bearer);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Office bearer deleted.' : 'Could not delete office bearer.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OfficeBearerProvider>();
    final bearers = provider.bearers;

    final body = Builder(
      builder: (context) {
        if (provider.isLoading && bearers.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.errorMessage != null && bearers.isEmpty) {
          return LoadingErrorView(
            message: provider.errorMessage!,
            onRetry: provider.loadBearers,
          );
        }
        if (bearers.isEmpty) {
          return EmptyStateView(
            icon: Icons.badge_outlined,
            title: 'No Office Bearers Added',
            message:
                'Add details for President, Secretary, and JCM Member for quick calling and emailing.',
            actionLabel: 'Add Office Bearer',
            onAction: () => _openForm(context),
          );
        }

        return RefreshIndicator(
          onRefresh: provider.loadBearers,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: bearers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final bearer = bearers[index];
              return _OfficeBearerCard(
                bearer: bearer,
                onEdit: () => _openForm(context, bearer: bearer),
                onDelete: () => _deleteBearer(context, bearer),
              );
            },
          ),
        );
      },
    );

    if (embedded) {
      return Scaffold(
        body: body,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(context),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Add Bearer'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Office Bearers')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Bearer'),
      ),
    );
  }
}

class _OfficeBearerCard extends StatelessWidget {
  const _OfficeBearerCard({
    required this.bearer,
    required this.onEdit,
    required this.onDelete,
  });

  final OfficeBearer bearer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrivateMediaImage(
                  storedPath: bearer.photoPath,
                  width: 60,
                  height: 60,
                  isCircular: true,
                  fallbackLabel: bearer.name,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withAlpha(26),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          bearer.role.label,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bearer.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bearer.mobile,
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        bearer.email,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        LauncherUtils.callNumber(context, bearer.mobile),
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: const Text('Call'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        LauncherUtils.sendEmail(context, bearer.email),
                    icon: const Icon(Icons.email_outlined, size: 18),
                    label: const Text('Email'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
