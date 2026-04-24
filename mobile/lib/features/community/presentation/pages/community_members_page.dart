import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../providers/community_provider.dart';
import '../../domain/entities/community_member_entity.dart';

class CommunityMembersPage extends ConsumerStatefulWidget {
  final String communityId;

  const CommunityMembersPage({super.key, required this.communityId});

  @override
  ConsumerState<CommunityMembersPage> createState() => _CommunityMembersPageState();
}

class _CommunityMembersPageState extends ConsumerState<CommunityMembersPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(communityProvider.notifier).fetchMembers(widget.communityId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(communityProvider);
    final members = state.members;
    final community = state.selectedCommunity;
    
    // Check if user is owner/admin/mod
    // For simplicity, we assume we can show the list. Actions will be restricted in UI.

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? AppColors.white : AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Üyeler (${members.length})',
          style: TextStyle(
            color: isDark ? AppColors.white : AppColors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: state.isLoading && members.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: members.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final member = members[index];
                return _buildMemberItem(member, isDark, community?.id == widget.communityId ? community : null);
              },
            ),
    );
  }

  Widget _buildMemberItem(CommunityMemberEntity member, bool isDark, dynamic community) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                ? NetworkImage(member.avatarUrl!)
                : null,
            child: member.avatarUrl == null || member.avatarUrl!.isEmpty
                ? const Icon(Icons.person)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _getRoleName(member.role),
                  style: TextStyle(
                    color: _getRoleColor(member.role),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Actions button (if current user has permission - simplified for now)
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMemberActions(member),
          ),
        ],
      ),
    );
  }

  String _getRoleName(int role) {
    switch (role) {
      case 4: return 'Sahip';
      case 3: return 'Admin';
      case 2: return 'Moderatör';
      default: return 'Üye';
    }
  }

  Color _getRoleColor(int role) {
    switch (role) {
      case 4: return Colors.purple;
      case 3: return Colors.red;
      case 2: return Colors.blue;
      default: return Colors.grey;
    }
  }

  void _showMemberActions(CommunityMemberEntity member) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Rolü Değiştir'),
                onTap: () {
                  Navigator.pop(context);
                  _showRoleSelection(member);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_remove_outlined, color: Colors.orange),
                title: const Text('Topluluktan Çıkar', style: TextStyle(color: Colors.orange)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmAction(
                    'Çıkar',
                    '${member.userName} isimli üyeyi topluluktan çıkarmak istediğinize emin misiniz?',
                    () => ref.read(communityProvider.notifier).removeMember(widget.communityId, member.userId),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.block_outlined, color: Colors.red),
                title: const Text('Engelle', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                   _confirmAction(
                    'Engelle',
                    '${member.userName} isimli üyeyi engellemek istediğinize emin misiniz?',
                    () => ref.read(communityProvider.notifier).banMember(widget.communityId, member.userId, 'Kural ihlali'),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRoleSelection(CommunityMemberEntity member) {
    final roles = [
      {'name': 'Üye', 'value': 1},
      {'name': 'Moderatör', 'value': 2},
      {'name': 'Admin', 'value': 3},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${member.userName} için rol seçin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: roles.map((r) => ListTile(
            title: Text(r['name'] as String),
            onTap: () {
              ref.read(communityProvider.notifier).changeRole(
                widget.communityId,
                member.userId,
                r['value'] as int,
              );
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _confirmAction(String title, String message, Future<bool> Function() action) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await action();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? 'İşlem başarılı.' : 'İşlem başarısız.')),
                );
              }
            },
            child: Text(title, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
