import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import 'package:mobile/features/notes/presentation/pages/note_detail_page.dart';
import 'package:mobile/features/repository/domain/entities/member_entity.dart';
import 'package:mobile/features/repository/domain/entities/repository_entity.dart';
import 'package:mobile/features/repository/domain/models/create_invitation_request.dart';
import 'package:mobile/features/repository/presentation/widgets/user_search_invite_field.dart';
import 'package:mobile/features/repository/domain/models/update_repository_request.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/layout/custom_app_bar.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class RepositoryDetailPage extends ConsumerStatefulWidget {
  final RepositoryEntity repository;
  final bool isOwnProfile;
  const RepositoryDetailPage({super.key, required this.repository, this.isOwnProfile = true});

  @override
  ConsumerState<RepositoryDetailPage> createState() =>
      _RepositoryDetailPageState();
}

class _RepositoryDetailPageState extends ConsumerState<RepositoryDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late RepositoryEntity _repo;

  List<NoteListItem> _notes = [];
  bool _notesLoading = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late VisibilityType _selectedVisibility;
  String? _currentUserId;
  bool _isInitLoaded = false;

  Color _selectedColor = AppColors.brandPrimary;
  final List<Color> _availableColors = [
    const Color(0xFF10B981), // Emerald
    const Color(0xFF6366F1), // Indigo
    const Color(0xFFF43F5E), // Rose
    const Color(0xFFF59E0B), // Amber
    const Color(0xFF8B5CF6), // Violet
    const Color(0xFF0EA5E9), // Sky
  ];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository;
    _nameCtrl = TextEditingController(text: _repo.name);
    _descCtrl = TextEditingController(text: _repo.description ?? '');
    _selectedVisibility = _repo.visibility;
    _selectedColor = _parseColor(_repo.color);
    _initData();
  }

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return AppColors.brandPrimary;
    try {
      String hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return AppColors.brandPrimary;
    }
  }

  Future<void> _initData() async {
    // ownerId, backend'deki domain Users tablosundan geliyor → app_user_id key'i kullanılmalı.
    // user_id ise Auth tablosundaki GUID (farklı değer). Önce app_user_id'yi dene.
    String? uid = await DioClient.instance.storage.read('app_user_id');
    uid ??= await DioClient.instance.storage.read('user_id');
    uid ??= await DioClient.instance.storage.read('uid');
    
    if (!mounted) return;
    
    _currentUserId = uid;
    _loadNotes();
    
    await ref.read(repositoryProvider.notifier).fetchMembers(_repo.id);
    
    if (mounted) {
      setState(() {
        _isInitLoaded = true;
        // TabController'ı sahiplik durumuna göre başlatıyoruz
        _tabController = TabController(length: _isOwner ? 3 : 2, vsync: this);
      });
    }
  }

  bool get _isOwner {
    if (_currentUserId == null) return false;
    // Check repository ownerId first
    if (_repo.ownerId == _currentUserId) return true;
    // Check members list - role 4 means Owner
    final rState = ref.read(repositoryProvider);
    try {
      final m = rState.members.firstWhere((x) => x.userId == _currentUserId);
      return m.role == 4; // 4 = Owner
    } catch (_) {
      return false;
    }
  }

  bool _hasWriteAccess() {
    if (_currentUserId == null) return false;
    if (_repo.ownerId == _currentUserId) return true;
    final rState = ref.read(repositoryProvider);
    try {
      final m = rState.members.firstWhere((x) => x.userId == _currentUserId);
      // Write access: 2 = Contributor, 3 = Admin, 4 = Owner
      return m.role == 2 || m.role == 3 || m.role == 4;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    if (_isInitLoaded) _tabController.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() => _notesLoading = true);
    try {
      final notes = await NoteRepositoryImpl().getNotesByRepository(_repo.id);
      if (mounted) setState(() => _notes = notes);
    } finally {
      if (mounted) setState(() => _notesLoading = false);
    }
  }

  Future<void> _showInviteSheet(bool isDark) async {
    String invitedUserName = '';
    int role = 2; // Default: Contributor
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSS) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 32),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.n900.withOpacity(0.95)
                    : AppColors.n0.withOpacity(0.97),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                    color: AppColors.lightPrimary.withOpacity(0.15), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.n700 : AppColors.n200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Kullanıcı Davet Et',
                      style: GoogleFonts.lexend(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.n900)),
                  const SizedBox(height: 6),
                  Text('Depoya erişim vermek için kullanıcı ID girin',
                      style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: isDark ? AppColors.n400 : AppColors.n500)),
                  const SizedBox(height: 24),
                  UserSearchInviteField(
                    isDark: isDark,
                    onUserNameChanged: (name) =>
                        setSS(() => invitedUserName = name),
                  ),
                  const SizedBox(height: 20),
                  Text('Rol',
                      style: GoogleFonts.lexend(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.n400 : AppColors.n500)),
                  const SizedBox(height: 10),
                  Row(children: [
                    _roleBtn(2, 'Katkıcı', role, isDark,
                        (v) => setSS(() => role = v)),
                    const SizedBox(width: 10),
                    _roleBtn(1, 'Üye', role, isDark,
                        (v) => setSS(() => role = v)),
                  ]),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.brandPrimary.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6))
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () async {
                          Navigator.pop(ctx);
                          if (invitedUserName.trim().isEmpty) return;
                          final ok = await ref
                              .read(repositoryProvider.notifier)
                              .sendInvitation(CreateInvitationRequest(
                                  repositoryId: _repo.id,
                                  invitedUserName: invitedUserName.trim(),
                                  role: role));
                          if (mounted) {
                            CloverAlert.show(
                              context,
                              title: ok ? 'Başarılı' : 'Hata',
                              message: ok ? 'Davet başarıyla gönderildi.' : 'Davet gönderilemedi.',
                              type: ok ? CloverAlertType.success : CloverAlertType.error,
                            );
                          }
                        },
                        child: Text('Davet Gönder',
                            style: GoogleFonts.lexend(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleMemberAction(String action, MemberEntity m) async {
    final n = ref.read(repositoryProvider.notifier);
    if (action == 'editor') {
      await n.updateMemberRole(_repo.id, m.userId, 2); // Contributor
    } else if (action == 'viewer') {
      await n.updateMemberRole(_repo.id, m.userId, 1); // Member
    } else if (action == 'remove') {
      if (await _confirm('Üyeyi Kaldır',
          '${m.fullName ?? m.userName} depodan kaldırılsın mı?')) {
        await n.removeMember(_repo.id, m.userId);
      }
    }
  }

  Future<void> _saveSettings() async {
    if (_nameCtrl.text.trim().isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Depo adı boş olamaz.',
        type: CloverAlertType.warning,
      );
      return;
    }
    final ok = await ref.read(repositoryProvider.notifier).updateRepository(
          _repo.id,
          UpdateRepositoryRequest(
            name: _nameCtrl.text.trim(),
            description: _descCtrl.text.trim().isEmpty
                ? null
                : _descCtrl.text.trim(),
            visibility: _selectedVisibility,
          ),
        );
    if (ok && mounted) {
      // Header'ın anında güncellenmesi için _repo state'ini yeni verilerle yenile
      setState(() {
        _repo = RepositoryEntity(
          id: _repo.id,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          visibility: _selectedVisibility,
          ownerId: _repo.ownerId,
          ownerName: _repo.ownerName,
          noteCount: _repo.noteCount,
          memberCount: _repo.memberCount,
          createdAt: _repo.createdAt,
        );
      });
    }
    CloverAlert.show(
      context,
      title: ok ? 'Başarılı' : 'Hata',
      message: ok ? 'Değişiklikler kaydedildi.' : 'Kaydedilemedi.',
      type: ok ? CloverAlertType.success : CloverAlertType.error,
    );
  }
  Future<void> _deleteRepo() async {
    CloverAlert.show(
      context,
      title: 'Depoyu Sil',
      message: 'Bu işlem geri alınamaz. Emin misiniz?',
      type: CloverAlertType.error,
      confirmText: 'Depoyu Sil',
      onConfirm: () async {
        final ok = await ref.read(repositoryProvider.notifier).deleteRepository(_repo.id);
        if (ok && mounted) Navigator.pop(context);
      },
    );
  }

  Future<bool> _confirm(String title, String body) async {
    final completer = Completer<bool>();
    CloverAlert.show(
      context,
      title: title,
      message: body,
      type: CloverAlertType.warning,
      confirmText: 'Onayla',
      cancelText: 'İptal',
      onConfirm: () => completer.complete(true),
      onCancel: () => completer.complete(false),
    );
    return completer.future;
  }

  void _snack(String msg) => CloverAlert.show(context, title: 'Bilgi', message: msg);

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    if (!_isInitLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.n50;
    final repoState = ref.watch(repositoryProvider);
    
    // We should re-check tab length if members change, but Flutter TabController 
    // requires a new instance if length changes. For simplicity, we assume _hasWriteAccess 
    // is stable enough from _repo.ownerId, plus after initial load.
    final bool canEdit = _hasWriteAccess();
    final bool isOwner = _isOwner;

    return Scaffold(
      backgroundColor: bg,
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: -1,
        isHubOpen: false,
        onTap: (i) {
          Navigator.popUntil(context, (r) => r.isFirst);
          MainWrapper.globalKey.currentState?.switchToTab(i);
        },
        onAddTap: () {
          Navigator.popUntil(context, (r) => r.isFirst);
          MainWrapper.globalKey.currentState?.openHub();
        },
      ),
      body: Column(
        children: [
          SliverPageLayout.box(context),
          _RepoHeader(
              repo: _repo,
              isDark: isDark,
              isOwner: isOwner,
              onInvite: () => _showInviteSheet(isDark),
              onSettingsTap: () => _tabController.animateTo(2)),
          if (_isInitLoaded)
            _PremiumTabBar(controller: _tabController, isDark: isDark, isOwner: isOwner),
          Expanded(
            child: _isInitLoaded 
              ? TabBarView(
                  controller: _tabController,
                  children: [
                    _NotesTab(
                        notes: _notes,
                        isLoading: _notesLoading,
                        isDark: isDark),
                    _MembersTab(
                        members: repoState.members,
                        isLoading: repoState.isLoading,
                        isDark: isDark,
                        isOwner: isOwner,
                        onInvite: () => _showInviteSheet(isDark),
                        onAction: _handleMemberAction),
                    if (isOwner)
                      _SettingsTab(
                          nameCtrl: _nameCtrl,
                          descCtrl: _descCtrl,
                          visibility: _selectedVisibility,
                          isDark: isDark,
                          isLoading: repoState.isLoading,
                          onVisibilityChanged: (v) =>
                              setState(() => _selectedVisibility = v),
                          onSave: _saveSettings,
                          onDelete: _deleteRepo),
                  ],
                )
              : const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }

  // ─── Shared small widgets ───

  Widget _premiumField(TextEditingController ctrl, String label, String hint,
      bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.n400 : AppColors.n500)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          style: TextStyle(
              color: isDark ? AppColors.white : AppColors.n900, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
                color: isDark ? AppColors.n600 : AppColors.n400, fontSize: 14),
            filled: true,
            fillColor: isDark ? AppColors.n800 : AppColors.n100,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _roleBtn(int value, String label, int selected, bool isDark,
      Function(int) onTap) {
    final active = selected == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGradient : null,
          color: active ? null : (isDark ? AppColors.n800 : AppColors.n100),
          borderRadius: BorderRadius.circular(12),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: AppColors.brandPrimary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ]
              : null,
        ),
        child: Text(label,
            style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: active
                    ? AppColors.white
                    : (isDark ? AppColors.n400 : AppColors.n500))),
      ),
    );
  }
}

// ═══════════════════════════════════════
// HEADER
// ═══════════════════════════════════════

class _RepoHeader extends StatelessWidget {
  final RepositoryEntity repo;
  final bool isDark;
  final bool isOwner;
  final VoidCallback onInvite;
  final VoidCallback onSettingsTap;
  const _RepoHeader({
    required this.repo,
    required this.isDark,
    required this.isOwner,
    required this.onInvite,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final visLabel = repo.visibility.toDisplayString();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n900 : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: isDark
                ? AppColors.brandPrimary.withOpacity(0.12)
                : AppColors.brandPrimary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
              color: AppColors.brandPrimary.withOpacity(isDark ? 0.06 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8)),
          BoxShadow(
              color: AppColors.n950.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.folder_rounded,
                color: AppColors.brandPrimary, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(repo.name,
                    style: GoogleFonts.lexend(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.n900),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (repo.description != null &&
                    repo.description!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(repo.description!,
                      style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: isDark ? AppColors.n500 : AppColors.n400),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 10),
                Row(children: [
                  _chip(Icons.description_outlined,
                      '${repo.noteCount} Not', isDark),
                  const SizedBox(width: 8),
                  _chip(Icons.group_outlined,
                      '${repo.memberCount} Üye', isDark),
                  const SizedBox(width: 8),
                  _visibilityChip(visLabel),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, bool isDark) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon,
          size: 12,
          color: isDark ? AppColors.n500 : AppColors.n400),
      const SizedBox(width: 4),
      Text(label,
          style: GoogleFonts.lexend(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.n400 : AppColors.n500)),
    ]);
  }

  Widget _visibilityChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: GoogleFonts.lexend(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.brandPrimary)),
    );
  }
}

// ═══════════════════════════════════════
// CUSTOM TAB BAR
// ═══════════════════════════════════════

class _PremiumTabBar extends StatelessWidget {
  final TabController controller;
  final bool isDark;
  final bool isOwner;
  const _PremiumTabBar({required this.controller, required this.isDark, required this.isOwner});

  Widget _buildTab(String text, int index) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isSelected = controller.index == index;
        final isDarkCtx = Theme.of(context).brightness == Brightness.dark;

        return Tab(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.brandPrimary.withOpacity(isDarkCtx ? 0.2 : 0.1)
                  : AppColors.transparent,
              borderRadius: BorderRadius.circular(24),
              border: isSelected
                  ? Border.all(color: AppColors.brandPrimary.withOpacity(0.2), width: 1)
                  : null,
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.brandPrimary
                    : (isDarkCtx ? AppColors.white.withOpacity(0.5) : Colors.grey.shade600),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkCtx = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDarkCtx ? AppColors.darkBackground : AppColors.lightBackground,
        border: Border(
          bottom: BorderSide(
            color: isDarkCtx
                ? AppColors.white.withOpacity(0.05)
                : AppColors.lightBorder.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        indicator: UnderlineTabIndicator(
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 2.0,
          ),
          insets: const EdgeInsets.symmetric(horizontal: 16),
        ),
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        tabs: [
          _buildTab('Notlar', 0),
          _buildTab('Üyeler', 1),
          if (isOwner) _buildTab('Ayarlar', 2),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════
// TAB 1 — NOTLAR
// ═══════════════════════════════════════

class _NotesTab extends StatelessWidget {
  final List<NoteListItem> notes;
  final bool isLoading;
  final bool isDark;
  const _NotesTab(
      {required this.notes, required this.isLoading, required this.isDark});

  static const _typeColor = {
    'pdf': Color(0xFFEF4444),
    'doc': Color(0xFF3B82F6),
    'docx': Color(0xFF3B82F6),
    'ppt': Color(0xFFF97316),
    'pptx': Color(0xFFF97316),
    'xls': Color(0xFF22C55E),
    'xlsx': Color(0xFF22C55E),
  };

  static const _typeIcon = {
    'pdf': Icons.picture_as_pdf_rounded,
    'doc': Icons.article_rounded,
    'docx': Icons.article_rounded,
    'ppt': Icons.slideshow_rounded,
    'pptx': Icons.slideshow_rounded,
    'xls': Icons.table_chart_rounded,
    'xlsx': Icons.table_chart_rounded,
  };

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.brandPrimary)));
    }
    if (notes.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.brandPrimary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.description_outlined,
                size: 34, color: AppColors.brandPrimary),
          ),
          const SizedBox(height: 16),
          Text('Henüz not eklenmemiş',
              style: GoogleFonts.lexend(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.n400 : AppColors.n500)),
          const SizedBox(height: 6),
          Text('Bu depoya not eklemek için + butonunu kullan',
              style: GoogleFonts.lexend(
                  fontSize: 12,
                  color: isDark ? AppColors.n600 : AppColors.n400)),
        ]),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) {
        final note = notes[i];
        final type = note.fileType.toLowerCase();
        final color = _typeColor[type] ?? AppColors.n400;
        final icon = _typeIcon[type] ?? Icons.insert_drive_file_rounded;
        return GestureDetector(
          onTap: () => Navigator.push(ctx,
              MaterialPageRoute(
                  builder: (_) =>
                      NoteDetailPage(noteItem: note, title: note.title))),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.n900 : AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? AppColors.n800
                      : AppColors.n100),
              boxShadow: [
                BoxShadow(
                    color: AppColors.n950.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(note.title,
                          style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.white : AppColors.n900),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      if (note.creatorName != null) ...[
                        const SizedBox(height: 3),
                        Text(note.creatorName!,
                            style: GoogleFonts.lexend(
                                fontSize: 12,
                                color: isDark ? AppColors.n500 : AppColors.n400)),
                      ],
                    ]),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(note.fileType.toUpperCase(),
                    style: GoogleFonts.lexend(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ),
            ]),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════
// TAB 2 — ÜYELER
// ═══════════════════════════════════════

class _MembersTab extends StatelessWidget {
  final List<MemberEntity> members;
  final bool isLoading;
  final bool isDark;
  final bool isOwner;
  final VoidCallback onInvite;
  final Future<void> Function(String, MemberEntity) onAction;

  const _MembersTab({
    required this.members,
    required this.isLoading,
    required this.isDark,
    required this.isOwner,
    required this.onInvite,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Text('${members.length} Üye',
                    style: GoogleFonts.lexend(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.n500 : AppColors.n400)),
                const Spacer(),
                if (isOwner)
                  GestureDetector(
                    onTap: onInvite,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.brandPrimary.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.person_add_outlined,
                            size: 14, color: AppColors.white),
                        const SizedBox(width: 6),
                        Text('Davet Et',
                            style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.white)),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isLoading)
          const SliverFillRemaining(
              child: Center(
                  child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(AppColors.brandPrimary))))
        else if (members.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.group_outlined,
                      size: 30, color: AppColors.brandPrimary),
                ),
                const SizedBox(height: 14),
                Text('Henüz üye yok',
                    style: GoogleFonts.lexend(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.n400 : AppColors.n500)),
              ]),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _MemberTile(
                    member: members[i],
                    isDark: isDark,
                    canEdit: isOwner,
                    onAction: onAction),
                childCount: members.length,
              ),
            ),
          ),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  final MemberEntity member;
  final bool isDark;
  final bool canEdit;
  final Future<void> Function(String, MemberEntity) onAction;
  const _MemberTile(
      {required this.member, required this.isDark, required this.canEdit, required this.onAction});

  Color get _roleColor => member.isOwner
      ? AppColors.brandPrimary
      : member.role >= 2
          ? const Color(0xFF3B82F6)
          : AppColors.n400;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n900 : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.n800 : AppColors.n100),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: _roleColor.withOpacity(0.15),
          backgroundImage:
              member.avatarUrl != null ? NetworkImage(member.avatarUrl!) : null,
          child: member.avatarUrl == null
              ? Text(
                  (member.fullName != null && member.fullName!.isNotEmpty 
                      ? member.fullName! 
                      : (member.userName.isNotEmpty ? member.userName : "?"))
                      .substring(0, 1)
                      .toUpperCase(),
                  style: TextStyle(
                      color: _roleColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16))
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(member.fullName ?? member.userName,
                style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.white : AppColors.n900)),
            const SizedBox(height: 3),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(member.roleName,
                  style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _roleColor)),
            ),
          ]),
        ),
        if (canEdit && !member.isOwner)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                size: 18,
                color: isDark ? AppColors.n500 : AppColors.n400),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            onSelected: (a) => onAction(a, member),
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'editor',
                  child: Row(children: [
                    const Icon(Icons.edit_outlined, size: 16),
                    const SizedBox(width: 10),
                    Text('Katkıcı yap',
                        style: GoogleFonts.lexend(fontSize: 13)),
                  ])),
              PopupMenuItem(
                  value: 'viewer',
                  child: Row(children: [
                    const Icon(Icons.visibility_outlined, size: 16),
                    const SizedBox(width: 10),
                    Text('Üye yap',
                        style: GoogleFonts.lexend(fontSize: 13)),
                  ])),
              const PopupMenuDivider(),
              PopupMenuItem(
                  value: 'remove',
                  child: Row(children: [
                    const Icon(Icons.person_remove_outlined,
                        size: 16, color: AppColors.errorPrimary),
                    const SizedBox(width: 10),
                    Text('Kaldır',
                        style: GoogleFonts.lexend(
                            fontSize: 13,
                            color: AppColors.errorPrimary)),
                  ])),
            ],
          ),
      ]),
    );
  }
}

// ═══════════════════════════════════════
// TAB 3 — AYARLAR
// ═══════════════════════════════════════

class _SettingsTab extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController descCtrl;
  final VisibilityType visibility;
  final bool isDark;
  final bool isLoading;
  final Function(VisibilityType) onVisibilityChanged;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  const _SettingsTab({
    required this.nameCtrl,
    required this.descCtrl,
    required this.visibility,
    required this.isDark,
    required this.isLoading,
    required this.onVisibilityChanged,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final subtle = isDark ? AppColors.n500 : AppColors.n400;
    final card = isDark ? AppColors.n900 : AppColors.white;
    final border = isDark ? AppColors.n800 : AppColors.n100;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      physics: const BouncingScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Info card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('Depo Bilgileri', subtle),
            const SizedBox(height: 16),
            _label('Depo Adı *', subtle),
            _field(nameCtrl, 'Depo adını girin', isDark, card, border),
            const SizedBox(height: 16),
            _label('Açıklama', subtle),
            _field(descCtrl, 'Açıklama (isteğe bağlı)', isDark, card, border,
                maxLines: 3),
          ]),
        ),
        const SizedBox(height: 12),

        // Visibility card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('Görünürlük', subtle),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.n800 : AppColors.n100,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(children: [
                _visOpt(VisibilityType.public.toDisplayString(), VisibilityType.public, context),
                _visOpt(VisibilityType.private.toDisplayString(), VisibilityType.private, context),
                _visOpt(VisibilityType.followersOnly.toDisplayString(), VisibilityType.followersOnly, context),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 20),

        // Save button
        SizedBox(
          width: double.infinity,
          height: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: AppColors.brandPrimary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6))
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: isLoading ? null : onSave,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.white))
                  : Text('Değişiklikleri Kaydet',
                      style: GoogleFonts.lexend(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.white)),
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Danger zone
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.errorPrimary.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppColors.errorPrimary.withOpacity(0.15)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.warning_amber_rounded,
                  size: 16, color: AppColors.errorPrimary.withOpacity(0.7)),
              const SizedBox(width: 6),
              Text('TEHLİKELİ ALAN',
                  style: GoogleFonts.lexend(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppColors.errorPrimary.withOpacity(0.7))),
            ]),
            const SizedBox(height: 12),
            Text('Depoyu Sil',
                style: GoogleFonts.lexend(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.errorPrimary)),
            const SizedBox(height: 4),
            Text(
                'Tüm notlar ve üye ilişkileri kalıcı olarak silinir. Bu işlem geri alınamaz.',
                style: GoogleFonts.lexend(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.errorPrimary.withOpacity(0.65))),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: AppColors.errorPrimary.withOpacity(0.5)),
                foregroundColor: AppColors.errorPrimary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text('Depoyu Sil',
                  style: GoogleFonts.lexend(
                      fontSize: 13, fontWeight: FontWeight.bold)),
              onPressed: onDelete,
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _sectionLabel(String text, Color color) => Text(text,
      style: GoogleFonts.lexend(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.6,
          color: color));

  Widget _label(String text, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: GoogleFonts.lexend(
              fontSize: 13, fontWeight: FontWeight.w600, color: color)));

  Widget _field(
    TextEditingController ctrl,
    String hint,
    bool isDark,
    Color card,
    Color border, {
    int maxLines = 1,
  }) {
    final heading = isDark ? AppColors.white : AppColors.n900;
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: TextStyle(color: heading, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: isDark ? AppColors.n600 : AppColors.n400, fontSize: 14),
        filled: true,
        fillColor: isDark ? AppColors.n800 : AppColors.n50,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.brandPrimary, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _visOpt(String label, VisibilityType value, BuildContext context) {
    final isSelected = visibility == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onVisibilityChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: AppColors.brandPrimary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3))
                  ]
                : null,
          ),
          child: Center(
            child: Text(label,
                style: GoogleFonts.lexend(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? AppColors.white
                        : (isDark ? AppColors.n500 : AppColors.n400))),
          ),
        ),
      ),
    );
  }
}
