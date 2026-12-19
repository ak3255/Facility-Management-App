import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_utils.dart';
import '../../../providers/facility_provider.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_error_view.dart';
import 'facility_form_screen.dart';

class FacilityDetailScreen extends StatelessWidget {
  const FacilityDetailScreen({super.key});

  Future<void> _openForm(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FacilityFormScreen()),
    );
  }

  Future<void> _deleteFacility(BuildContext context) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Facility Details?',
      message:
          'This will permanently remove the facility profile and its photo from this device.',
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<FacilityProvider>().deleteFacility();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Facility details deleted.'
              : 'Could not delete facility details.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FacilityProvider>();
    final facility = provider.facility;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facility Details'),
        actions: [
          if (facility != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit facility',
              onPressed: () => _openForm(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Delete facility',
              onPressed: () => _deleteFacility(context),
            ),
          ],
        ],
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && facility == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null && facility == null) {
            return LoadingErrorView(
              message: provider.errorMessage!,
              onRetry: provider.loadFacility,
            );
          }
          if (facility == null) {
            return EmptyStateView(
              icon: Icons.apartment_rounded,
              title: 'No Facility Details Added',
              message:
                  'Add your facility name, photo, description, and contact details so they appear on the dashboard.',
              actionLabel: 'Add Facility Details',
              onAction: () => _openForm(context),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (facility.photoPath != null &&
                        facility.photoPath!.isNotEmpty)
                      PrivateMediaImage(
                        storedPath: facility.photoPath,
                        width: double.infinity,
                        height: 210,
                        borderRadius: 0,
                        fallbackIcon: Icons.apartment_rounded,
                      )
                    else
                      Container(
                        width: double.infinity,
                        height: 140,
                        color: theme.colorScheme.primary.withAlpha(20),
                        child: Icon(
                          Icons.apartment_rounded,
                          size: 56,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            facility.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            facility.description,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (facility.address != null || facility.contactInfo != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (facility.address != null)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.location_on_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            title: const Text('Address'),
                            subtitle: Text(facility.address!),
                          ),
                        if (facility.address != null &&
                            facility.contactInfo != null)
                          const Divider(height: 16),
                        if (facility.contactInfo != null)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.contact_phone_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            title: const Text('Contact Information'),
                            subtitle: Text(facility.contactInfo!),
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'Last updated: ${AppDateUtils.formatShortDate(facility.updatedAt)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Facility Details'),
              ),
            ],
          );
        },
      ),
    );
  }
}
