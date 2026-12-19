import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/calendar_event.dart';
import '../../../models/holiday.dart';
import '../../../providers/event_provider.dart';
import '../../../providers/holiday_provider.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/live_date_time_banner.dart';
import 'event_form_screen.dart';

class _CalendarEntry {
  const _CalendarEntry.event(this.event) : holiday = null;
  const _CalendarEntry.holiday(this.holiday) : event = null;

  final CalendarEvent? event;
  final Holiday? holiday;

  bool get isHoliday => holiday != null;
}

class CalendarEventsScreen extends StatefulWidget {
  const CalendarEventsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CalendarEventsScreen> createState() => _CalendarEventsScreenState();
}

class _CalendarEventsScreenState extends State<CalendarEventsScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = AppDateUtils.dateOnly(DateTime.now());

  Future<void> _openEventForm({CalendarEvent? existing}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          existing: existing,
          initialDate: _selectedDay,
        ),
      ),
    );
  }

  Future<void> _deleteEvent(CalendarEvent event) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Event?',
      message: 'Delete "${event.title}" from the calendar?',
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<EventProvider>().deleteEvent(event);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Event deleted.' : 'Could not delete event.'),
      ),
    );
  }

  Future<void> _pickMonthYear() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _focusedDay,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Jump to Month / Year',
    );
    if (selected != null && mounted) {
      setState(() {
        _focusedDay = selected;
        _selectedDay = AppDateUtils.dateOnly(selected);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final holidayProvider = context.watch<HolidayProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final allEvents = eventProvider.events;
    final allHolidays = holidayProvider.allHolidays;

    List<_CalendarEntry> entriesForDay(DateTime day) {
      final target = AppDateUtils.dateOnly(day);
      final dayHolidays = allHolidays
          .where((h) => AppDateUtils.dateOnly(h.date) == target)
          .map(_CalendarEntry.holiday);
      final dayEvents = allEvents
          .where((e) => AppDateUtils.dateOnly(e.date) == target)
          .map(_CalendarEntry.event);
      return [...dayHolidays, ...dayEvents];
    }

    final selectedEntries = entriesForDay(_selectedDay);

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      children: [
        const LiveDateTimeBanner(compact: true),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: TableCalendar<_CalendarEntry>(
              firstDay: DateTime(2000, 1, 1),
              lastDay: DateTime(2100, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: CalendarFormat.month,
              startingDayOfWeek: StartingDayOfWeek.monday,
              eventLoader: entriesForDay,
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = AppDateUtils.dateOnly(selected);
                  _focusedDay = focused;
                });
              },
              onPageChanged: (focused) {
                setState(() => _focusedDay = focused);
              },
              onHeaderTapped: (_) => _pickMonthYear(),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha(46),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
                selectedDecoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                outsideDaysVisible: false,
              ),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events.isEmpty) return null;
                  final hasHoliday = events.any((e) => e.isHoliday);
                  final hasEvent = events.any((e) => !e.isHoliday);
                  return Positioned(
                    bottom: 4,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasHoliday)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            decoration: const BoxDecoration(
                              color: Colors.deepOrange,
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (hasEvent)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const _LegendDot(color: Colors.deepOrange, label: 'Holiday'),
            const SizedBox(width: 16),
            _LegendDot(color: colorScheme.primary, label: 'Event'),
            const Spacer(),
            TextButton.icon(
              onPressed: _pickMonthYear,
              icon: const Icon(Icons.date_range_outlined, size: 18),
              label: const Text('Month / Year'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                AppDateUtils.formatDisplayDate(_selectedDay),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _openEventForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add Event'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedEntries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No holidays or events scheduled for this date.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            ),
          )
        else
          ...selectedEntries.map((entry) {
            if (entry.isHoliday) {
              final h = entry.holiday!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEDE5),
                      child: Icon(
                        Icons.celebration_rounded,
                        color: Colors.deepOrange,
                      ),
                    ),
                    title: Text(
                      h.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      h.description.isEmpty
                          ? 'Holiday'
                          : 'Holiday • ${h.description}',
                    ),
                  ),
                ),
              );
            }
            final e = entry.event!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primary.withAlpha(30),
                    child: Icon(
                      Icons.event_note_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    e.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(e.time),
                      if (e.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(e.description),
                      ],
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _openEventForm(existing: e);
                      if (value == 'delete') _deleteEvent(e);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );

    if (widget.embedded) {
      return Scaffold(
        appBar: AppBar(title: const Text('Calendar & Events')),
        body: body,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openEventForm(),
          icon: const Icon(Icons.add),
          label: const Text('Add Event'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar & Events')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEventForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
