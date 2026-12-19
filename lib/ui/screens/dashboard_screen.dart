import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/event_provider.dart';
import '../../providers/facility_provider.dart';
import '../../providers/holiday_provider.dart';
import '../../providers/member_provider.dart';
import '../../providers/office_bearer_provider.dart';
import '../../providers/other_facility_provider.dart';
import '../widgets/avatar_image.dart';
import '../widgets/live_date_time_banner.dart';
import 'backup/backup_restore_screen.dart';
import 'calendar/calendar_events_screen.dart';
import 'facility/facility_detail_screen.dart';
import 'facility/facility_form_screen.dart';
import 'holidays/holiday_list_screen.dart';
import 'members/members_directory_screen.dart';
import 'office_bearers/office_bearers_screen.dart';
import 'other_facilities/other_facilities_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onSwitchTab,
  });

  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final facilityProvider = context.watch<FacilityProvider>();
    final bearerProvider = context.watch<OfficeBearerProvider>();
    final memberProvider = context.watch<MemberProvider>();
    final holidayProvider = context.watch<HolidayProvider>();
    final eventProvider = context.watch<EventProvider>();
    final otherFacilityProvider = context.watch<OtherFacilityProvider>();

    final facility = facilityProvider.facility;
    final upcomingEvents = eventProvider.upcomingEvents;
    final upcomingHolidays = holidayProvider.upcomingHolidays;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final quickAccessItems = [
      _QuickCardItem(
        title: 'Facility Details',
        subtitle: facility != null ? 'Configured' : 'Add details',
        icon: Icons.apartment_rounded,
        color: const Color(0xFF1565C0),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FacilityDetailScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Office Bearers',
        subtitle: '${bearerProvider.bearers.length} contacts',
        icon: Icons.badge_outlined,
        color: const Color(0xFF0277BD),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const OfficeBearersScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Members Directory',
        subtitle: '${memberProvider.members.length} members',
        icon: Icons.groups_outlined,
        color: const Color(0xFF00838F),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MembersDirectoryScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Holiday List',
        subtitle: '${holidayProvider.allHolidays.length} holidays',
        icon: Icons.celebration_outlined,
        color: const Color(0xFFEF6C00),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const HolidayListScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Calendar & Events',
        subtitle: '${eventProvider.events.length} events',
        icon: Icons.calendar_month_outlined,
        color: const Color(0xFF283593),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CalendarEventsScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Other Facilities',
        subtitle: '${otherFacilityProvider.facilities.length} items',
        icon: Icons.meeting_room_outlined,
        color: const Color(0xFF2E7D32),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const OtherFacilitiesScreen()),
        ),
      ),
      _QuickCardItem(
        title: 'Backup & Restore',
        subtitle: 'AES-256 encrypted',
        icon: Icons.backup_outlined,
        color: const Color(0xFF455A64),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BackupRestoreScreen()),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appName,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (facility != null && facility.name.trim().isNotEmpty)
              Text(
                facility.name,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => onSwitchTab(4),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            facilityProvider.loadFacility(),
            bearerProvider.loadBearers(),
            memberProvider.loadMembers(),
            holidayProvider.loadHolidays(),
            eventProvider.loadEvents(),
            otherFacilityProvider.loadAll(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const LiveDateTimeBanner(),
            const SizedBox(height: 16),
            // Facility Profile Card
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => facility != null
                        ? const FacilityDetailScreen()
                        : const FacilityFormScreen(),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: facility == null
                      ? Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withAlpha(26),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.add_business_outlined,
                                color: colorScheme.primary,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Set Up Facility Profile',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add facility name, photo, and description to personalize this dashboard.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PrivateMediaImage(
                              storedPath: facility.photoPath,
                              width: 78,
                              height: 78,
                              borderRadius: 14,
                              fallbackIcon: Icons.apartment_rounded,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    facility.name,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    facility.description,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (facility.address != null) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            facility.address!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Access',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 640 ? 3 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                  ),
                  itemCount: quickAccessItems.length,
                  itemBuilder: (context, index) {
                    final item = quickAccessItems[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: item.onTap,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: item.color.withAlpha(30),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.color,
                                  size: 22,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Upcoming Events',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => onSwitchTab(2),
                  child: const Text('View Calendar'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (upcomingEvents.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No upcoming events scheduled.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < upcomingEvents.length && i < 4; i++) ...[
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primary.withAlpha(26),
                          child: Icon(
                            Icons.event_outlined,
                            color: colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          upcomingEvents[i].title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${AppDateUtils.formatDisplayDate(upcomingEvents[i].date)} • ${upcomingEvents[i].time}',
                        ),
                        onTap: () => onSwitchTab(2),
                      ),
                      if (i < upcomingEvents.length - 1 && i < 3)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Upcoming Holidays',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HolidayListScreen(),
                    ),
                  ),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (upcomingHolidays.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No upcoming holidays added.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0;
                        i < upcomingHolidays.length && i < 3;
                        i++) ...[
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFFEDE5),
                          child: Icon(
                            Icons.celebration_outlined,
                            color: Colors.deepOrange,
                          ),
                        ),
                        title: Text(
                          upcomingHolidays[i].name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          AppDateUtils.formatDisplayDate(
                            upcomingHolidays[i].date,
                          ),
                        ),
                      ),
                      if (i < upcomingHolidays.length - 1 && i < 2)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickCardItem {
  const _QuickCardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
