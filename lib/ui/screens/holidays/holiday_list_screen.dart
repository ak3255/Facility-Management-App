import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/holiday.dart';
import '../../../providers/holiday_provider.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_error_view.dart';
import 'holiday_form_screen.dart';

class HolidayListScreen extends StatefulWidget {
  const HolidayListScreen({super.key});

  @override
  State<HolidayListScreen> createState() => _HolidayListScreenState();
}

class _HolidayListScreenState extends State<HolidayListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<HolidayProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Holiday? holiday}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HolidayFormScreen(existing: holiday),
      ),
    );
  }

  Future<void> _deleteHoliday(Holiday holiday) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Holiday?',
      message: 'Delete "${holiday.name}" from the holiday list?',
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<HolidayProvider>().deleteHoliday(holiday);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Holiday deleted.' : 'Could not delete holiday.'),
      ),
    );
  }

  Future<void> _importHolidays() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json', 'csv'],
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;

      final content = await File(path).readAsString();
      final isJson = path.toLowerCase().endsWith('.json');
      if (!mounted) return;

      final count = await context
          .read<HolidayProvider>()
          .importHolidaysFromFileContent(content, isJson: isJson);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $count holidays successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Import failed: Ensure JSON [{"name","date":"YYYY-MM-DD","description"}] or CSV (name,date,description).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HolidayProvider>();
    final holidays = provider.holidays;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Holiday List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: 'Import JSON/CSV holidays',
            onPressed: _importHolidays,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search holidays...',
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: provider.selectedYear,
                        decoration: const InputDecoration(
                          labelText: 'Year',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        items: provider.availableYears
                            .map(
                              (year) => DropdownMenuItem(
                                value: year,
                                child: Text('$year'),
                              ),
                            )
                            .toList(),
                        onChanged: (y) {
                          if (y != null) provider.setYear(y);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        initialValue: provider.selectedMonth,
                        decoration: const InputDecoration(
                          labelText: 'Month',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('All Months'),
                          ),
                          for (var m = 1; m <= 12; m++)
                            DropdownMenuItem<int?>(
                              value: m,
                              child: Text(
                                DateFormat('MMMM').format(DateTime(2024, m)),
                              ),
                            ),
                        ],
                        onChanged: provider.setMonth,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading && holidays.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.errorMessage != null && holidays.isEmpty) {
                  return LoadingErrorView(
                    message: provider.errorMessage!,
                    onRetry: provider.loadHolidays,
                  );
                }
                if (holidays.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.celebration_outlined,
                    title: 'No Holidays Found',
                    message:
                        'Add holidays manually or import a local JSON/CSV holiday schedule.',
                    actionLabel: 'Add Holiday',
                    onAction: () => _openForm(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: provider.loadHolidays,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: holidays.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final holiday = holidays[index];
                      final isUpcoming = holiday.isUpcoming;

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isUpcoming
                                ? colorScheme.primary.withAlpha(115)
                                : theme.dividerColor.withAlpha(64),
                            width: isUpcoming ? 1.5 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          leading: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isUpcoming
                                  ? colorScheme.primary
                                  : colorScheme.primary.withAlpha(26),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('MMM')
                                      .format(holiday.date)
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isUpcoming
                                        ? Colors.white
                                        : colorScheme.primary,
                                  ),
                                ),
                                Text(
                                  '${holiday.date.day}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: isUpcoming
                                        ? Colors.white
                                        : colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  holiday.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (isUpcoming)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withAlpha(30),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Upcoming',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(AppDateUtils.formatDisplayDate(holiday.date)),
                              if (holiday.description.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(holiday.description),
                              ],
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') _openForm(holiday: holiday);
                              if (value == 'delete') _deleteHoliday(holiday);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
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
        label: const Text('Add Holiday'),
      ),
    );
  }
}
