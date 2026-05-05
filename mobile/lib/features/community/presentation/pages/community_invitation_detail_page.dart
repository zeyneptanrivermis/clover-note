import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../providers/community_provider.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class CommunityInvitationDetailPage extends ConsumerStatefulWidget {
  final String invitationId;

  const CommunityInvitationDetailPage({super.key, required this.invitationId});

  @override
  ConsumerState<CommunityInvitationDetailPage> createState() =>
      _CommunityInvitationDetailPageState();
}

class _CommunityInvitationDetailPageState extends ConsumerState<CommunityInvitationDetailPage> {
  bool _actionLoading = false;
  bool _fetchCompleted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(communityProvider.notifier).fetchMyInvitations();
      if (mounted) setState(() => _fetchCompleted = true);
    });
  }

  Future<void> _accept(String id) async {
    setState(() => _actionLoading = true);
    final success =
        await ref.read(communityProvider.notifier).acceptInvitation(id);
    if (!mounted) return;
    setState(() => _actionLoading = false);
    if (success) {
      CloverAlert.show(
        context,
        title: 'Başarılı',
        message: 'Davet kabul edildi!',
        type: CloverAlertType.success,
      );
      Navigator.pop(context);
    } else {
      CloverAlert.show(
        context,
        title: 'Hata',
        message: 'Davet kabul edilemedi.',
        type: CloverAlertType.error,
      );
    }
  }

  Future<void> _decline(String id) async {
    setState(() => _actionLoading = true);
    final success =
        await ref.read(communityProvider.notifier).declineInvitation(id);
    if (!mounted) return;
    setState(() => _actionLoading = false);
    if (success) {
      CloverAlert.show(
        context,
        title: 'Başarılı',
        message: 'Davet reddedildi.',
        type: CloverAlertType.success,
      );
      Navigator.pop(context);
    } else {
      CloverAlert.show(
        context,
        title: 'Hata',
        message: 'Davet reddedilemedi.',
        type: CloverAlertType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(communityProvider);

    if (!_fetchCompleted || state.isLoading) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: _buildAppBar(isDark),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final invitation = state.invitations
        .where((i) => i.id == widget.invitationId)
        .firstOrNull;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: _buildAppBar(isDark),
      body: invitation == null
          ? _buildNotFound(isDark)
          : _buildContent(invitation, isDark),
    );
  }

  AppBar _buildAppBar(bool isDark) => AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? AppColors.white : AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TOPLULUK DAVETİ',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? AppColors.white : AppColors.black,
          ),
        ),
        centerTitle: true,
      );

  Widget _buildNotFound(bool isDark) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mail_outline,
                  size: 64,
                  color: isDark ? AppColors.white38 : AppColors.black38),
              const SizedBox(height: 16),
              Text(
                'Davet bulunamadı',
                style: GoogleFonts.lexend(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bu davet zaten yanıtlanmış veya süresi dolmuş olabilir.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: isDark ? AppColors.white38 : AppColors.black38,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildContent(invitation, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bilgi kartı
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.lightPrimary.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.groups_outlined,
                      color: AppColors.lightPrimary, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invitation.communityName,
                        style: GoogleFonts.lexend(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bir topluluğa davet edildiniz',
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color:
                              isDark ? AppColors.white38 : AppColors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _infoRow(Icons.person_outline, 'Davet Eden',
              invitation.invitedByName.isNotEmpty ? invitation.invitedByName : 'Bilinmiyor', isDark),
          const SizedBox(height: 12),
          _infoRow(Icons.badge_outlined, 'Size Verilecek Rol',
              invitation.roleName, isDark),
          const SizedBox(height: 12),
          _infoRow(
            Icons.schedule,
            'Davet Tarihi',
            '${invitation.createdAt.day}.${invitation.createdAt.month}.${invitation.createdAt.year}',
            isDark,
          ),
          const SizedBox(height: 12),
          _infoRow(
            Icons.info_outline,
            'Durum',
            invitation.status == 1 ? 'Bekliyor' : (invitation.status == 2 ? 'Kabul Edildi' : 'Reddedildi'),
            isDark,
            valueColor: invitation.status == 1 
                ? AppColors.lightPrimary
                : (invitation.status == 2 ? Colors.green : Colors.redAccent)
          ),

          const SizedBox(height: 40),

          if (_actionLoading)
            const Center(child: CircularProgressIndicator())
          else if (invitation.status == 1) // Pending
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _decline(invitation.id),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Reddet',
                      style: GoogleFonts.lexend(
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _accept(invitation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    child: Text(
                      'Kabul Et',
                      style: GoogleFonts.lexend(
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (invitation.status == 2 ? Colors.green : Colors.redAccent).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (invitation.status == 2 ? Colors.green : Colors.redAccent).withOpacity(0.2),
                ),
              ),
              child: Text(
                'Bu davet zaten yanıtlanmış.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontWeight: FontWeight.bold,
                  color: invitation.status == 2 ? Colors.green : Colors.redAccent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(
      IconData icon, String label, String value, bool isDark, {Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.white.withOpacity(0.03)
            : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.06)
              : AppColors.black.withOpacity(0.06),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.lightPrimary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.lexend(
                  fontSize: 11,
                  color: isDark ? AppColors.white38 : AppColors.black38,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? (isDark ? AppColors.white : AppColors.black),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
