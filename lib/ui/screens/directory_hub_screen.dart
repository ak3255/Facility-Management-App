import 'package:flutter/material.dart';

import 'members/members_directory_screen.dart';
import 'office_bearers/office_bearers_screen.dart';

class DirectoryHubScreen extends StatelessWidget {
  const DirectoryHubScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Contacts & Directory'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.badge_outlined), text: 'Office Bearers'),
              Tab(icon: Icon(Icons.groups_outlined), text: 'Members'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            OfficeBearersScreen(embedded: true),
            MembersDirectoryScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
