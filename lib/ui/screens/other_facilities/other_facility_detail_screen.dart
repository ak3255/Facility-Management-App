import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/launcher_utils.dart';
import '../../../models/other_facility.dart';
import '../../../providers/other_facility_provider.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/confirm_delete_dialog.dart';
import 'other_facility_form_screen.dart';

class OtherFacilityDetailScreen extends StatelessWidget {
  const OtherFacilityDetailScreen({super.key, required this.facilityId});

  final int facilityId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OtherFacilityProvider>();
    OtherFacility? facility;
    for (final item in provider.facilities) {
      if (item.id == facilityId) {
        facility = item;
        break;
      }
    }

    if (facility == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Facility')),
        body: const Center(child: Text('Facility record not found.')),
      );
    }

    final current = facility;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OtherFacilityFormScreen(existing: current),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await ConfirmDeleteDialog.show(
                context,
                title: 'Delete Facility?',
                message: 'Delete "${current.name}" permanently?',
              );
              if (!confirmed || !context.mounted) return;
              final ok = await provider.deleteFacility(current);
              if (ok && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrivateMediaImage(
                  storedPath: current.photoPath,
                  width: double.infinity,
                  height: 200,
                  borderRadius: 0,
                  fallbackIcon: Icons.meeting_room_outlined,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (current.categoryName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withAlpha(26),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            current.categoryName!,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        current.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        current.description,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (current.location != null ||
              current.contactPerson != null ||
              current.contactNumber != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (current.location != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_on_outlined),
                        title: const Text('Location'),
                        subtitle: Text(current.location!),
                      ),
                    if (current.contactPerson != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline),
                        title: const Text('Contact Person'),
                        subtitle: Text(current.contactPerson!),
                      ),
                    if (current.contactNumber != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.phone_outlined),
                        title: const Text('Contact Number'),
                        subtitle: Text(current.contactNumber!),
                        trailing: IconButton(
                          icon: const Icon(Icons.call),
                          onPressed: () => LauncherUtils.callNumber(
                            context,
                            current.contactNumber!,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
