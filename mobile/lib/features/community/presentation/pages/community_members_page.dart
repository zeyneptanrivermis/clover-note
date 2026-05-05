import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../providers/community_provider.dart';
import '../../domain/entities/community_member_entity.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';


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

  void _showInviteSearch(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _InviteSearchSheet(
        communityId: widget.communityId,
        isDark: isDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(communityProvider);
    final members = state.members;
    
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
          style: GoogleFonts.lexend(
            color: isDark ? AppColors.white : AppColors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person_add_outlined, color: isDark ? AppColors.white : AppColors.black),
            onPressed: () => _showInviteSearch(isDark),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: state.isLoading && members.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: members.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final member = members[index];
                return _buildMemberItem(member, isDark);
              },
            ),
    );
  }

  Widget _buildMemberItem(CommunityMemberEntity member, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.white.withOpacity(0.05) : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.white.withOpacity(0.05) : AppColors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                ? NetworkImage(member.avatarUrl!)
                : null,
            backgroundColor: AppColors.brandPrimary.withOpacity(0.1),
            child: member.avatarUrl == null || member.avatarUrl!.isEmpty
                ? Icon(Icons.person, color: AppColors.brandPrimary.withOpacity(0.5))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.userName,
                  style: GoogleFonts.lexend(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
                Text(
                  _getRoleName(member.role),
                  style: GoogleFonts.lexend(
                    color: _getRoleColor(member.role),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.more_horiz, color: isDark ? AppColors.white38 : AppColors.black38),
            onPressed: () => _showMemberActions(member),
          ),
        ],
      ),
    );
  }

  String _getRoleName(int role) {
    switch (role) {
      case 4: return 'SAHİP';
      case 3: return 'ADMİN';
      case 2: return 'MODERATÖR';
      default: return 'ÜYE';
    }
  }

  Color _getRoleColor(int role) {
    switch (role) {
      case 4: return const Color(0xFF8B5CF6);
      case 3: return const Color(0xFFEF4444);
      case 2: return const Color(0xFF3B82F6);
      default: return Colors.grey;
    }
  }

  void _showMemberActions(CommunityMemberEntity member) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkShell : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: Text('Rolü Değiştir', style: GoogleFonts.lexend()),
                onTap: () {
                  Navigator.pop(context);
                  _showRoleSelection(member);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_remove_outlined, color: AppColors.errorPrimary),
                title: Text('Topluluktan Çıkar', style: GoogleFonts.lexend(color: AppColors.errorPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmAction(
                    'Çıkar',
                    '${member.userName} isimli üyeyi topluluktan çıkarmak istediğinize emin misiniz?',
                    () => ref.read(communityProvider.notifier).removeMember(widget.communityId, member.userId),
                  );
                },
              ),
              const SizedBox(height: 12),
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

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.darkShell : AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('${member.userName} için rol seçin', style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...roles.map((r) => ListTile(
              title: Text(r['name'] as String, style: GoogleFonts.lexend()),
              onTap: () {
                ref.read(communityProvider.notifier).changeRole(
                  widget.communityId,
                  member.userId,
                  r['value'] as int,
                );
                Navigator.pop(context);
              },
            )).toList(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _confirmAction(String title, String message, Future<bool> Function() action) {
    CloverAlert.show(
      context,
      title: title,
      message: message,
      type: CloverAlertType.error,
      confirmText: 'Kaldır',
      onConfirm: () async {
        final success = await action();
        if (mounted) {
          CloverAlert.show(
            context,
            title: success ? 'Başarılı' : 'Hata',
            message: success ? 'İşlem başarılı.' : 'İşlem başarısız.',
            type: success ? CloverAlertType.success : CloverAlertType.error,
          );
        }
      },
    );
  }
}

class _InviteSearchSheet extends ConsumerStatefulWidget {
  final String communityId;
  final bool isDark;

  const _InviteSearchSheet({required this.communityId, required this.isDark});

  @override
  ConsumerState<_InviteSearchSheet> createState() => _InviteSearchSheetState();
}

class _InviteSearchSheetState extends ConsumerState<_InviteSearchSheet> {
  final _ctrl = TextEditingController();
  final _dio = DioClient.instance.dio;

  List<UserSearchResult> _results = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 3) {
      setState(() { _results = []; _isLoading = false; });
      return;
    }
    setState(() => _isLoading = true);
    try {
      final response = await _dio.get(
        ApiEndpoints.globalSearch,
        queryParameters: {'query': query.trim()},
      );
      final raw = response.data is Map && response.data['data'] != null
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>? ?? {};
      final users = ((raw['users'] ?? raw['Users']) as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(UserSearchResult.fromJson)
          .toList();
      if (mounted) setState(() { _results = users; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _results = []; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              style: GoogleFonts.lexend(color: widget.isDark ? AppColors.white : AppColors.black),
              decoration: InputDecoration(
                hintText: 'Kullanıcı adı veya isim...',
                hintStyle: GoogleFonts.lexend(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: AppColors.brandPrimary),
                filled: true,
                fillColor: widget.isDark ? AppColors.white.withOpacity(0.05) : AppColors.black.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              onChanged: _search,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
                : _results.isEmpty
                    ? Center(child: Text(_ctrl.text.isEmpty ? 'Aramaya başlayın' : 'Sonuç bulunamadı', style: GoogleFonts.lexend(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _results.length,
                        itemBuilder: (context, index) => _buildUserResultItem(_results[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserResultItem(UserSearchResult user) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
        child: user.avatarUrl == null ? const Icon(Icons.person) : null,
      ),
      title: Text(user.userName, style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
      subtitle: Text(user.fullName, style: GoogleFonts.lexend(fontSize: 12, color: Colors.grey)),
      trailing: ElevatedButton(
        onPressed: () async {
          final success = await ref.read(communityProvider.notifier).inviteUser(widget.communityId, user.id, 1);
          if (mounted) {
            CloverAlert.show(
              context,
              title: success ? 'Başarılı' : 'Hata',
              message: success ? '${user.userName} davet edildi!' : 'Davet gönderilemedi.',
              type: success ? CloverAlertType.success : CloverAlertType.error,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Text('Davet Et', style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
