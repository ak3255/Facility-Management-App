import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/other_facility.dart';
import '../../../providers/other_facility_provider.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_error_view.dart';
import 'other_facility_detail_screen.dart';
import 'other_facility_form_screen.dart';

class OtherFacilitiesScreen extends StatefulWidget {
  const OtherFacilitiesScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OtherFacilitiesScreen> createState() => _OtherFacilitiesScreenState();
}

class _OtherFacilitiesScreenState extends State<OtherFacilitiesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<OtherFacilityProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({OtherFacility? facility}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtherFacilityFormScreen(existing: facility),
      ),
    );
  }

  Future<void> _openDetail(OtherFacility facility) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtherFacilityDetailScreen(facilityId: facility.id!),
      ),
    );
  }

  Future<void> _deleteFacility(OtherFacility facility) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Facility?',
      message: 'Delete "${facility.name}" permanently?',
    );
    if (!confirmed || !mounted) return;
    final ok =
        await context.read<OtherFacilityProvider>().deleteFacility(facility);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Facility deleted.' : 'Could not delete facility.'),
      ),
    );
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Facility Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g., Fitness Center, Canteen, Study Room',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    final created =
        await context.read<OtherFacilityProvider>().addCustomCategory(name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created != null
              ? 'Category "${created.name}" added.'
              : 'Could not add category (it may already exist).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OtherFacilityProvider>();
    final facilities = provider.facilities;
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Other Facilities'),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: 'Add custom category',
            onPressed: _showAddCategoryDialog,
          ),
          IconButton(
            icon: Icon(
              provider.isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
            tooltip: provider.isGridView ? 'List view' : 'Grid view',
            onPressed: provider.toggleViewMode,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search facilities by name or location...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
              ),
              onChanged: provider.setSearchQuery,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: provider.selectedCategoryId == null,
                    onSelected: (_) => provider.setCategoryFilter(null),
                  ),
                ),
                for (final cat in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.name),
                      selected: provider.selectedCategoryId == cat.id,
                      onSelected: (_) => provider.setCategoryFilter(
                        provider.selectedCategoryId == cat.id ? null : cat.id,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && facilities.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.errorMessage != null && facilities.isEmpty) {
                  return LoadingErrorView(
                    message: provider.errorMessage!,
                    onRetry: provider.loadAll,
                  );
                }
                if (facilities.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.domain_add_outlined,
                    title: 'No Facilities Found',
                    message:
                        'Add meeting rooms, guest houses, libraries, or create custom categories.',
                    actionLabel: 'Add Facility',
                    onAction: () => _openForm(),
                  );
                }

                if (provider.isGridView) {
                  return RefreshIndicator(
                    onRefresh: provider.loadAll,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount =
                            constraints.maxWidth >= 600 ? 3 : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: facilities.length,
                          itemBuilder: (context, index) {
                            final item = facilities[index];
                            return _FacilityGridCard(
                              facility: item,
                              onTap: () => _openDetail(item),
                              onEdit: () => _openForm(facility: item),
                              onDelete: () => _deleteFacility(item),
                            );
                          },
                        );
                      },
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: provider.loadAll,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: facilities.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = facilities[index];
                      return _FacilityListCard(
                        facility: item,
                        onTap: () => _openDetail(item),
                        onEdit: () => _openForm(facility: item),
                        onDelete: () => _deleteFacility(item),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Facility'),
      ),
    );
  }
}

class _FacilityListCard extends StatelessWidget {
  const _FacilityListCard({
    required this.facility,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final OtherFacility facility;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PrivateMediaImage(
                storedPath: facility.photoPath,
                width: 68,
                height: 68,
                borderRadius: 12,
                fallbackIcon: Icons.meeting_room_outlined,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (facility.categoryName != null)
                      Text(
                        facility.categoryName!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Text(
                      facility.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      facility.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    if (facility.location != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        facility.location!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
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
        ),
      ),
    );
  }
}

class _FacilityGridCard extends StatelessWidget {
  const _FacilityGridCard({
    required this.facility,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final OtherFacility facility;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrivateMediaImage(
              storedPath: facility.photoPath,
              width: double.infinity,
              height: 100,
              borderRadius: 0,
              fallbackIcon: Icons.meeting_room_outlined,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (facility.categoryName != null)
                      Text(
                        facility.categoryName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      facility.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        facility.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: onEdit,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.edit_outlined, size: 18),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: onDelete,
                          child: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
