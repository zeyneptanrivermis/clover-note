import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../providers/repository_provider.dart';
import '../widgets/user_search_invite_field.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/models/create_invitation_request.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';

class RepositoryManagementPage extends ConsumerStatefulWidget {
  final String repoName;
  final String repositoryId;

  const RepositoryManagementPage({
    super.key,
    required this.repoName,
    required this.repositoryId,
  });

  @override
  ConsumerState<RepositoryManagementPage> createState() =>
      _RepositoryManagementPageState();
}

class _RepositoryManagementPageState
    extends ConsumerState<RepositoryManagementPage> {
  @override
  void initState() {
    super.initState();
    if (widget.repositoryId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(repositoryProvider.notifier)
            .fetchMembers(widget.repositoryId);
      });
    }
  }

  Future<void> _showInviteDialog() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    String invitedUserName = '';
    int selectedRole = 3; // Viewer default

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Kullanıcı Davet Et',
              style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserSearchInviteField(
                isDark: isDark,
                onUserNameChanged: (name) =>
                    setDialogState(() => invitedUserName = name),
              ),
              const SizedBox(height: 16),
              HubSelect<int>(
                label: 'Rol',
                value: selectedRole,
                items: const [
                  HubSelectItem(value: 2, label: 'Editör', icon: Icons.edit_rounded),
                  HubSelectItem(value: 3, label: 'Görüntüleyici', icon: Icons.visibility_rounded),
                ],
                onChanged: (v) => setDialogState(() => selectedRole = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                if (invitedUserName.trim().isEmpty) return;
                final success = await ref
                    .read(repositoryProvider.notifier)
                    .sendInvitation(CreateInvitationRequest(
                      repositoryId: widget.repositoryId,
                      invitedUserName: invitedUserName.trim(),
                      role: selectedRole,
                    ));
                if (mounted) {
                  final error = ref.read(repositoryProvider).actionError;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          success ? 'Davet gönderildi.' : (error ?? 'Davet gönderilemedi.')),
                      backgroundColor: success ? Colors.green : Colors.redAccent,
                    ),
                  );
                }
              },
              child: const Text('Davet Et'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleMemberAction(
      String action, MemberEntity member, bool isDark) async {
    final notifier = ref.read(repositoryProvider.notifier);
    if (action == 'editor') {
      await notifier.updateMemberRole(widget.repositoryId, member.userId, 2);
    } else if (action == 'viewer') {
      await notifier.updateMemberRole(widget.repositoryId, member.userId, 3);
    } else if (action == 'remove') {
      final isSelf = member.userId == ref.read(authProvider).user?.id;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(isSelf ? 'Depodan Ayrıl' : 'Üyeyi Kaldır',
              style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
          content: Text(isSelf 
            ? 'Bu depodan ayrılmak istediğinize emin misiniz?'
            : '${member.fullName ?? member.userName} depodan kaldırılsın mı?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('İptal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kaldır'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await notifier.removeMember(widget.repositoryId, member.userId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final repoState = ref.watch(repositoryProvider);
    final members = repoState.members;
    
    final authState = ref.watch(authProvider);
    final currentUserId = authState.user?.id;
    
    // Yetki Kontrolü
    final myMember = members.where((m) => m.userId == currentUserId).firstOrNull;
    final bool canManage = myMember != null && (myMember.isOwner || myMember.role == 1); // 0=Sahip, 1=Admin
    final bool isRepoOwner = myMember?.isOwner ?? false;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? AppColors.white : AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'DEPO YÖNETİMİ',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? AppColors.white : AppColors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: repoState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Repo Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF6366F1).withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.folder_shared_outlined,
                            color: Color(0xFF6366F1), size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.repoName,
                                style: GoogleFonts.lexend(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.white
                                      : AppColors.black,
                                ),
                              ),
                              Text(
                                '${members.length} üye',
                                style: GoogleFonts.lexend(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.white38
                                      : AppColors.black38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Members Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'KATILIMCILAR',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: isDark ? AppColors.white38 : AppColors.black38,
                        ),
                      ),
                      if (canManage)
                        TextButton.icon(
                          onPressed: _showInviteDialog,
                          icon: const Icon(Icons.add,
                              size: 16, color: Color(0xFF6366F1)),
                          label: Text(
                            'Ekle',
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF6366F1),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (members.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Henüz üye yok.',
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          color: isDark ? AppColors.white38 : AppColors.black38,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        return _buildMemberTile(
                            members[index], isDark, canManage, currentUserId);
                      },
                    ),

                  if (isRepoOwner) ...[
                    const SizedBox(height: 32),
                    _buildSectionHeader('TEHLİKELİ ALAN', isDark),
                    const SizedBox(height: 12),
                    _buildDangerZone(isDark),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.lexend(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
        color: isDark ? AppColors.white38 : AppColors.black38,
      ),
    );
  }

  Widget _buildMemberTile(MemberEntity member, bool isDark, bool canManage, String? currentUserId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.white.withOpacity(0.02)
            : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF6366F1).withOpacity(0.2),
            backgroundImage: member.avatarUrl != null
                ? NetworkImage(member.avatarUrl!)
                : null,
            child: member.avatarUrl == null
                ? Text(
                    (member.fullName ?? member.userName)
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFF6366F1),
                        fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName ?? member.userName,
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
                Text(
                  member.roleName,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: member.isOwner
                        ? const Color(0xFF6366F1)
                        : (isDark ? AppColors.white38 : AppColors.black38),
                  ),
                ),
              ],
            ),
          ),
          if (!member.isOwner)
            if (canManage || member.userId == currentUserId)
              PopupMenuButton<String>(
                icon: Icon(Icons.keyboard_arrow_down,
                    size: 18,
                    color: isDark ? AppColors.white38 : AppColors.black38),
                onSelected: (action) => _handleMemberAction(action, member, isDark),
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  if (canManage && member.userId != currentUserId) ...[
                    const PopupMenuItem(value: 'viewer', child: Text('Görüntüleyici')),
                    const PopupMenuItem(value: 'editor', child: Text('Editör')),
                    const PopupMenuDivider(),
                  ],
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      member.userId == currentUserId ? 'Depodan Ayrıl' : 'Kaldır',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Depoyu Sil',
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Bu depoyu kalıcı olarak siler.',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: Colors.redAccent.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text('Depoyu Sil',
                      style:
                          GoogleFonts.lexend(fontWeight: FontWeight.bold)),
                  content: const Text(
                      'Bu depo kalıcı olarak silinecek. Emin misiniz?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('İptal')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Sil'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && mounted) {
                final success = await ref
                    .read(repositoryProvider.notifier)
                    .deleteRepository(widget.repositoryId);
                if (success && mounted) {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text(
              'Sil',
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
