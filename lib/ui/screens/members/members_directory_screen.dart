import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/launcher_utils.dart';
import '../../../models/member.dart';
import '../../../providers/member_provider.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_error_view.dart';
import 'member_form_screen.dart';

class MembersDirectoryScreen extends StatefulWidget {
  const MembersDirectoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<MembersDirectoryScreen> createState() => _MembersDirectoryScreenState();
}

class _MembersDirectoryScreenState extends State<MembersDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<MemberProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Member? member}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberFormScreen(existing: member),
      ),
    );
  }

  Future<void> _deleteMember(Member member) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      title: 'Delete Member?',
      message: 'Remove ${member.fullName} from the members directory?',
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<MemberProvider>().deleteMember(member);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Member deleted.' : 'Could not delete member.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MemberProvider>();
    final members = provider.members;
    final theme = Theme.of(context);

    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search members by name, phone, or email...',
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
        Expanded(
          child: Builder(
            builder: (context) {
              if (provider.isLoading && members.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (provider.errorMessage != null && members.isEmpty) {
                return LoadingErrorView(
                  message: provider.errorMessage!,
                  onRetry: provider.loadMembers,
                );
              }
              if (members.isEmpty) {
                return EmptyStateView(
                  icon: Icons.groups_outlined,
                  title: _searchController.text.isEmpty
                      ? 'No Members Added Yet'
                      : 'No Matching Members',
                  message: _searchController.text.isEmpty
                      ? 'Add facility members to keep phone numbers and emails handy offline.'
                      : 'Try adjusting your search query.',
                  actionLabel:
                      _searchController.text.isEmpty ? 'Add Member' : null,
                  onAction:
                      _searchController.text.isEmpty ? () => _openForm() : null,
                );
              }

              return RefreshIndicator(
                onRefresh: provider.loadMembers,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: members.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PrivateMediaImage(
                              storedPath: member.photoPath,
                              width: 52,
                              height: 52,
                              isCircular: true,
                              fallbackLabel: member.fullName,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.fullName,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () => LauncherUtils.callNumber(
                                      context,
                                      member.mobile,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.phone_outlined,
                                            size: 16,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            member.mobile,
                                            style: TextStyle(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  InkWell(
                                    onTap: () => LauncherUtils.sendEmail(
                                      context,
                                      member.email,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.email_outlined,
                                            size: 16,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              member.email,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') _openForm(member: member);
                                if (value == 'delete') _deleteMember(member);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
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
    );

    if (widget.embedded) {
      return Scaffold(
        body: content,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('Add Member'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Members Directory')),
      body: content,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Member'),
      ),
    );
  }
}
