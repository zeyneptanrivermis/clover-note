import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/payment/presentation/widgets/access_list_sheet.dart';
import 'package:mobile/features/payment/presentation/widgets/purchase_sheet.dart';
import 'package:mobile/features/payment/presentation/widgets/set_pricing_sheet.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/payment/domain/entities/pricing_entity.dart';
import '../../../../features/payment/presentation/providers/payment_provider.dart';
import '../../data/models/comment_model.dart';
import '../../data/models/note_list_item.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note_entity.dart';
import 'edit_note_page.dart';
import '../controllers/note_controller.dart';
import '../../domain/models/update_note_request.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../providers/bookmark_provider.dart';
import '../providers/collection_provider.dart';
import '../widgets/save_note_sheet.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  final String? noteId;
  final NoteEntity? noteEntity;
  final NoteListItem? noteItem;
  final String? title;
  final bool? isLiked;
  final bool? isSaved;

  final bool isSubPage;

  const NoteDetailPage({
    super.key,
    this.noteId,
    this.noteEntity,
    this.noteItem,
    this.title,
    this.isLiked,
    this.isSaved,
    this.isSubPage = false,
    // Legacy params kept for backward compatibility with callers
    String? author,
    String? date,
    String? description,
    String? likeCount,
    bool? isHandwritten,
    String? repositoryName,
    String? authorAvatarUrl,
  });

  @override
  ConsumerState<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  NoteListItem? _detail;
  List<CommentModel> _comments = [];
  bool _isLoading = true;
  bool _isLoadingComments = false;
  String? _error;
  bool _isLiked = false;
  int _likeCount = 0;
  bool _isCommenting = false;
  int? _selectedMarker;
  final TextEditingController _commentController = TextEditingController();
  final NoteRepositoryImpl _repo = NoteRepositoryImpl();
  String? _myProfileId; // Domain user ID — creatorId ile karşılaştırmak için

  String get _noteId =>
      widget.noteId ?? widget.noteItem?.id ?? widget.noteEntity?.id ?? '';

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked ?? false;
    if (widget.noteItem != null) {
      _detail = widget.noteItem;
      _isLiked = widget.noteItem!.isLiked;
      _likeCount = widget.noteItem!.likeCount;
      _isLoading = false;
      _fetchComments();
      _recordView();
      // Fetch /open in background to get SAS URL, isPaid, hasAccess
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchDetailSilent());
    } else {
      _fetchDetail();
    }
    Future.microtask(() {
      if (_noteId.isNotEmpty) {
        ref.read(bookmarkProvider.notifier).checkBookmarkStatus(_noteId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchPricing();
      _fetchMyProfileId();
    });
  }

  Future<void> _fetchPricing() async {
    if (_noteId.isEmpty) return;
    ref.read(paymentProvider.notifier).clearPricing();
    await ref.read(paymentProvider.notifier).fetchPricing(
          PaidResourceType.note,
          _noteId,
        );
  }

  Future<void> _fetchMyProfileId() async {
    try {
      final profile = await ProfileRepository().getProfile();
      if (profile.id != null && mounted) {
        setState(() => _myProfileId = profile.id);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetail() async {
    if (_noteId.isEmpty) {
      setState(() { _isLoading = false; _error = 'Not ID bulunamadı.'; });
      return;
    }
    final result = await _repo.getNoteDetail(_noteId);
    if (!mounted) return;
    setState(() {
      _detail = result;
      _isLoading = false;
      if (result == null) {
        _error = 'Bu nota erişilemiyor. Not özel veya ücretli olabilir.';
      } else {
        _isLiked = result.isLiked;
        _likeCount = result.likeCount;
      }
    });
    if (result != null) {
      _fetchComments();
      _recordView();
    }
  }

  Future<void> _fetchDetailSilent() async {
    if (_noteId.isEmpty) return;
    final result = await _repo.getNoteDetail(_noteId);
    if (!mounted || result == null) return;
    setState(() {
      _detail = result;
      _isLiked = result.isLiked;
      _likeCount = result.likeCount;
    });
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoadingComments = true);
    final comments = await _repo.getComments(_noteId);
    if (!mounted) return;
    setState(() {
      _comments = comments;
      _isLoadingComments = false;
    });
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final newComment = await _repo.addComment(_noteId, text);
    if (!mounted) return;
    setState(() {
      if (newComment != null) _comments.insert(0, newComment);
      _isCommenting = false;
      _commentController.clear();
    });
  }

  void _showCollectionSelector(String noteId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SaveNoteSheet(
        noteId: noteId,
        noteTitle: widget.title ?? '',
      ),
    );
  }

  Future<void> _toggleLike() async {
    final result = await _repo.toggleLike(_noteId);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _isLiked = result['isLiked'] as bool? ?? !_isLiked;
        _likeCount = result['count'] as int? ?? _likeCount;
      });
    } else {
      setState(() {
        _isLiked = !_isLiked;
        _likeCount += _isLiked ? 1 : -1;
      });
    }
  }

  Future<void> _recordView() async {
    await _repo.recordView(_noteId);
  }

  void _shareNote(NoteListItem detail) {
    final text = StringBuffer();
    text.write('📚 ${detail.title}');
    if (detail.creatorName != null && detail.creatorName!.isNotEmpty) {
      text.write('\n👤 ${detail.creatorName}');
    }
    if (detail.description != null && detail.description!.isNotEmpty) {
      text.write('\n\n${detail.description}');
    }
    text.write('\n\nCloverNote\'da keşfet 🍀');

    Share.share(text.toString(), subject: detail.title);
  }

  Future<void> _openNoteFile() async {
    if (_detail == null) return;
    final url = Uri.parse(_detail!.fileUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: widget.isSubPage ? null : CustomAppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: widget.isSubPage
            ? Column(children: [SliverPageLayout.box(context), const Expanded(child: Center(child: CircularProgressIndicator()))])
            : const Center(child: CircularProgressIndicator()),
      );
    }

    if (_detail == null) {
      return Scaffold(
        appBar: widget.isSubPage ? null : AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isSubPage) SliverPageLayout.box(context),
              Text(_error ?? 'Not bilgisi yüklenemedi.'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchDetail, child: const Text('Tekrar Dene')),
            ],
          ),
        ),
      );
    }

    final detail = _detail!;
    final hasRepo = detail.repositoryName != null && detail.repositoryName!.isNotEmpty;
    final hasAvatar = detail.creatorAvatarUrl != null && detail.creatorAvatarUrl!.isNotEmpty;

    final pricing = detail.pricing ?? ref.watch(paymentProvider).currentPricing;
    final isOwner = _myProfileId != null &&
        detail.creatorId != null &&
        detail.creatorId! == _myProfileId!;
    final isPaid = detail.isPaid;
    final hasAccess = detail.hasAccess;
    final isPaidAndLocked = isPaid && !hasAccess && !isOwner;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: widget.isSubPage ? null : CustomAppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: widget.isSubPage
                  ? MediaQuery.of(context).padding.bottom + 80
                  : 220,
            ),
            child: Column(
              children: [
                if (widget.isSubPage) SliverPageLayout.box(context),
                // Note Main Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(isDark ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author Info Header
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: hasAvatar ? NetworkImage(detail.creatorAvatarUrl!) : null,
                              backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                              child: !hasAvatar
                                  ? Icon(Icons.person, size: 20, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detail.creatorName ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                    ),
                                  ),
                                  if (hasRepo)
                                    RichText(
                                      text: TextSpan(
                                        text: 'şurada: ',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: detail.repositoryName,
                                            style: TextStyle(
                                              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Text(
                                      '${detail.createdAt.day}/${detail.createdAt.month}/${detail.createdAt.year}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (isOwner) ...[
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: Icon(Icons.edit_note_rounded, 
                                  size: 18, 
                                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
                                onPressed: () => _showEditNoteSheet(context, detail),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: Icon(Icons.sell_rounded, 
                                  size: 16, 
                                  color: AppColors.warningPrimary),
                                onPressed: () => showSetPricingSheet(
                                  context,
                                  resourceType: PaidResourceType.note,
                                  resourceId: _noteId,
                                  existing: pricing,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'NOT',
                                style: TextStyle(
                                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Title and Description
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    detail.title,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.white : AppColors.lightHeading,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            const SizedBox(height: 12),

                            if (detail.description != null && detail.description!.isNotEmpty) ...[
                              Text(
                                detail.description!,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: isDark ? AppColors.white.withOpacity(0.9) : AppColors.lightHeading.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // ── SATIN AL BUTONU (Sayfa İçinde - Ücretli ise) ──
                            if (isPaidAndLocked)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandPrimary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.brandPrimary.withOpacity(0.3)),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Bu not ücretlidir. Erişmek için satın almalısınız.',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : AppColors.lightHeading,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: pricing == null ? null : () async {
                                          await showPurchaseSheet(
                                            context,
                                            pricing: pricing!,
                                            resourceTitle: detail.title,
                                          );
                                          if (mounted) _fetchDetailSilent();
                                        },
                                        icon: const Icon(Icons.shopping_cart),
                                        label: Text(pricing == null
                                            ? 'Fiyat Yükleniyor...'
                                            : 'ŞİMDİ SATIN AL - ${pricing.formattedPrice}'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.brandPrimary,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(double.infinity, 50),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // PDF Preview
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              Container(
                                height: 400,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
                                  borderRadius: BorderRadius.circular(24),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      detail.fileUrl.toLowerCase().contains('.pdf')
                                          ? 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?q=80&w=1000&auto=format&fit=crop'
                                          : detail.fileUrl,
                                    ),
                                    fit: BoxFit.cover,
                                    opacity: isPaidAndLocked ? 0.3 : 0.6,
                                  ),
                                  border: Border.all(
                                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                  ),
                                ),
                                child: isPaidAndLocked
                                    ? null
                                    : Stack(
                                        children: [
                                          Align(
                                            alignment: Alignment.bottomCenter,
                                            child: Padding(
                                              padding: const EdgeInsets.all(16.0),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(16),
                                                child: BackdropFilter(
                                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(12),
                                                    decoration: BoxDecoration(
                                                      color: (isDark ? AppColors.darkSurface : AppColors.white).withOpacity(0.9),
                                                      borderRadius: BorderRadius.circular(16),
                                                      border: Border.all(
                                                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(Icons.picture_as_pdf, color: AppColors.lightPrimary, size: 28),
                                                        const SizedBox(width: 8),
                                                        Expanded(
                                                          child: Text(
                                                            '${detail.title.replaceAll(" ", "_")}.pdf',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.bold,
                                                              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                                            ),
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        GestureDetector(
                                                          onTap: _openNoteFile,
                                                          child: Container(
                                                            padding: const EdgeInsets.all(8),
                                                            decoration: BoxDecoration(
                                                              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                                              borderRadius: BorderRadius.circular(8),
                                                            ),
                                                            child: const Icon(Icons.open_in_new, color: AppColors.white, size: 20),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                              // Paid lock overlay
                              if (isPaidAndLocked)
                                Positioned.fill(
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                    child: Container(
                                      height: 400,
                                      decoration: BoxDecoration(
                                        color: (isDark ? AppColors.darkBackground : AppColors.lightBackground).withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: AppColors.warningPrimary.withOpacity(0.15),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.lock_rounded,
                                              color: AppColors.warningPrimary,
                                              size: 36,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Ücretli İçerik',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'İçeriği görüntülemek için satın alın',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: AppColors.brandGradient,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.transparent,
                                                shadowColor: Colors.transparent,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                              ),
                                              onPressed: () async {
                                                await showPurchaseSheet(
                                                  context,
                                                  pricing: pricing!,
                                                  resourceTitle: detail.title,
                                                );
                                                if (mounted) _fetchDetailSilent();
                                              },
                                              icon: const Icon(Icons.shopping_cart_rounded, color: AppColors.white, size: 16),
                                              label: Text(
                                                '${pricing!.formattedPrice} — Satın Al',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                  color: AppColors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Actions Footer
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: _toggleLike,
                              child: Row(
                                children: [
                                  Icon(
                                    _isLiked ? Icons.favorite : Icons.favorite_border,
                                    color: Colors.redAccent.withOpacity(_isLiked ? 1.0 : 0.8),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text('$_likeCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            _buildAction(
                              Icons.chat_bubble,
                              '${_comments.isNotEmpty ? _comments.length : detail.commentCount}',
                              isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => _shareNote(detail),
                              child: Icon(Icons.share_outlined, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, size: 22),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () {
                                _showCollectionSelector(detail.id);
                              },
                              child: Icon(
                                ref.watch(bookmarkProvider.select((s) => s.bookmarkStatus[detail.id] ?? false))
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_outline,
                                color: (ref.watch(bookmarkProvider.select((s) => s.bookmarkStatus[detail.id] ?? false)))
                                    ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                    : (isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Preview / İçindekiler — shown for everyone when note is paid+locked
                if (isPaidAndLocked && detail.description != null && detail.description!.isNotEmpty)
                  _buildPreviewCard(isDark, detail.description!),

                // Payment Section (For buyers only)
                if (!isOwner) _buildPaymentSection(isDark, isOwner: isOwner, pricing: pricing, isPaid: isPaid, hasAccess: hasAccess),

                // Community Section — only if note is in a repository
                if (hasRepo) _buildAboutCommunity(isDark, detail.repositoryName!),

                // Comments Section
                _buildCommentsSection(isDark),
              ],
            ),
          ),
          if (!widget.isSubPage)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomBottomNavBar(
                currentIndex: 0,
                isHubOpen: false,
                onTap: (index) {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.switchToTab(index);
                },
                onAddTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.openHub();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color.withOpacity(0.8), size: 20),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
      ],
    );
  }

  Widget _buildPreviewCard(bool isDark, String preview) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.brandPrimary.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.list_alt_rounded, color: AppColors.brandPrimary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'İçindekiler / Önizleme',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            preview,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection(bool isDark, {required bool isOwner, required PricingEntity? pricing, bool isPaid = false, bool hasAccess = true}) {
    final detail = _detail;

    if (detail == null) return const SizedBox.shrink();

    // For non-owners: only show if note is paid AND they don't have access yet
    if (!isOwner && (!isPaid || hasAccess)) return const SizedBox.shrink();
    // Pricing entity still needed for the checkout button
    if (!isOwner && pricing == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: pricing != null
              ? AppColors.warningPrimary.withOpacity(0.3)
              : isDark
                  ? AppColors.darkBorder.withOpacity(0.5)
                  : AppColors.lightBorder.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: isOwner
          ? _buildOwnerPricingControls(isDark, pricing)
          : _buildBuyerPricingView(isDark, pricing!, detail.title),
    );
  }

  Widget _buildOwnerPricingControls(bool isDark, PricingEntity? pricing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warningPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.sell_rounded,
                  color: AppColors.warningPrimary, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fiyatlandırma',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                  ),
                ),
                Text(
                  pricing != null && pricing.isActive
                      ? pricing.formattedPrice
                      : 'Henüz fiyat belirlenmedi',
                  style: TextStyle(
                    fontSize: 12,
                    color: pricing != null && pricing.isActive
                        ? AppColors.warningPrimary
                        : isDark
                            ? AppColors.darkSubtle
                            : AppColors.lightSubtle,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (pricing != null && pricing.isActive)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'AKTİF',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
            if (pricing != null && pricing.isActive) ...[
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showAccessListSheet(
                    context,
                    resourceType: PaidResourceType.note,
                    resourceId: _noteId,
                  ),
                  icon: const Icon(Icons.people_outline, size: 16),
                  label: const Text('Erişim Listesi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    side: BorderSide(
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.lightPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Fiyatlandırmayı Kapat',
                icon: Icon(Icons.lock_open_outlined,
                    color: AppColors.errorPrimary.withOpacity(0.7), size: 20),
                onPressed: () => _confirmDeactivate(isDark),
              ),
            ],
      ],
    );
  }

  Widget _buildBuyerPricingView(
      bool isDark, PricingEntity pricing, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.warningPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.lock_rounded,
              color: AppColors.warningPrimary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ücretli İçerik',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                ),
              ),
              Text(
                pricing.formattedPrice,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.warningPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandPrimary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: () async {
                await showPurchaseSheet(
                  context,
                  pricing: pricing,
                  resourceTitle: title,
                );
                if (mounted) _fetchDetailSilent();
              },
              child: const Text(
                'Satın Al',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDeactivate(bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.n800 : AppColors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Fiyatlandırmayı Kapat',
          style: TextStyle(
              color: isDark ? AppColors.white : AppColors.n900,
              fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Fiyatlandırmayı kapattığınızda yeni satış durur. Mevcut alıcılar etkilenmez.',
          style: TextStyle(
              color: isDark ? AppColors.n400 : AppColors.n500),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Vazgeç',
                style: TextStyle(
                    color: isDark ? AppColors.n400 : AppColors.n500)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorPrimary,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kapat',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(paymentProvider.notifier).deactivatePricing(
            PaidResourceType.note,
            _noteId,
          );
    }
  }

  Widget _buildAboutCommunity(bool isDark, String repoName) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : AppColors.white).withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.5),
                      width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(Icons.folder_outlined, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repoName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                  ),
                ),
                Text(
                  'Bağlı Olduğu Depo',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Yorumlar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 12),

          if (_isLoadingComments)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_comments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Henüz yorum yapılmamış.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ..._comments.map((c) => _buildCommentItem(
              isDark: isDark,
              userName: c.userName,
              userAvatarUrl: c.userAvatarUrl,
              content: c.content,
              time: '${c.created.day}/${c.created.month} ${c.created.hour.toString().padLeft(2,'0')}:${c.created.minute.toString().padLeft(2,'0')}',
            )),

          const SizedBox(height: 20),

          // Comment Input
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: !_isCommenting
                ? GestureDetector(
                    key: const ValueKey('comment_button'),
                    onTap: () => setState(() => _isCommenting = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_comment_rounded, size: 18, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
                          const SizedBox(width: 8),
                          Text(
                            'Yorum Ekle',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    key: const ValueKey('comment_input'),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface.withOpacity(0.9) : AppColors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.5),
                      width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(isDark ? 0.2 : 0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _commentController,
                          maxLines: null,
                          minLines: 1,
                          autofocus: true,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Düşüncelerini bir not bırak...',
                            hintStyle: TextStyle(
                              fontSize: 15,
                              color: isDark ? AppColors.darkSubtle.withOpacity(0.5) : AppColors.lightSubtle.withOpacity(0.5),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isCommenting = false;
                                  _commentController.clear();
                                });
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text('Vazgeç', style: TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _submitComment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                foregroundColor: AppColors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('Paylaş', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem({
    required bool isDark,
    required String userName,
    String? userAvatarUrl,
    required String content,
    required String time,
  }) {
    final hasAvatar = userAvatarUrl != null && userAvatarUrl.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundImage: hasAvatar ? NetworkImage(userAvatarUrl!) : null,
            backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
            child: !hasAvatar
                ? Icon(Icons.person, size: 14, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                      bottomLeft: Radius.circular(4),
                    ),
                    border: Border.all(
                      color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        content,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ),
                    ],
                  ),
                ),
                
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditNoteSheet(BuildContext context, NoteListItem note) async {
    final result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditNoteSheet(note: note),
    );
    if (result == true) {
      _fetchDetail();
    } else if (result == 'deleted') {
      if (!mounted) return;
      if (widget.isSubPage) {
        MainWrapper.globalKey.currentState?.closeSubPage();
      } else {
        Navigator.pop(context);
      }
    }
  }
}

class EditNoteSheet extends ConsumerStatefulWidget {
  final NoteListItem note;
  const EditNoteSheet({super.key, required this.note});

  @override
  ConsumerState<EditNoteSheet> createState() => _EditNoteSheetState();
}

class _EditNoteSheetState extends ConsumerState<EditNoteSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final NoteController _controller;
  late VisibilityType _visibility;
  PlatformFile? _selectedFile;
  bool _isUpdating = false;
  final NoteRepositoryImpl _deleteRepo = NoteRepositoryImpl();

  @override
  void initState() {
    super.initState();
    _controller = NoteController(ref);
    ref.read(bookmarkProvider.notifier).checkBookmarkStatus(widget.note.id);
    _titleController = TextEditingController(text: widget.note.title);
    _descriptionController = TextEditingController(text: widget.note.description);
    _visibility = widget.note.visibility;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await _controller.pickNoteFile();
    if (file != null) {
      setState(() => _selectedFile = file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.edit_note_rounded,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Notu Düzenle',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: headingColor,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            _label('Not Başlığı', isDark, headingColor),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: _inputDeco('Başlık girin...', isDark, headingColor),
              style: TextStyle(color: headingColor),
            ),
            const SizedBox(height: 20),
            
            _label('Açıklama / Önizleme', isDark, headingColor),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: _inputDeco('Açıklama girin...', isDark, headingColor),
              style: TextStyle(color: headingColor),
            ),
            const SizedBox(height: 20),
            
            _label('Görünürlük', isDark, headingColor),
            const SizedBox(height: 8),
            DropdownButtonFormField<VisibilityType>(
              value: _visibility,
              dropdownColor: bgColor,
              decoration: _inputDeco('', isDark, headingColor),
              items: [VisibilityType.public, VisibilityType.private, VisibilityType.followersOnly].map((v) {
                return DropdownMenuItem(
                  value: v,
                  child: Text(v.toDisplayString(), style: TextStyle(color: headingColor)),
                );
              }).toList(),
              onChanged: (val) => setState(() => _visibility = val!),
            ),
            const SizedBox(height: 20),

            _label('Dosyayı Güncelle', isDark, headingColor),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface.withOpacity(0.5) : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedFile != null 
                      ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary) 
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.file_present_rounded, 
                      size: 20,
                      color: _selectedFile != null 
                        ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary) 
                        : headingColor.withOpacity(0.5)
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedFile != null ? _selectedFile!.name : 'Yeni dosya seç (opsiyonel)',
                        style: TextStyle(color: headingColor, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isUpdating ? null : _updateNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isUpdating
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Değişiklikleri Kaydet',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: _isUpdating ? null : _deleteNote,
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                label: const Text(
                  'Notu Sil',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark, Color headingColor) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: headingColor.withOpacity(0.6),
    ),
  );

  InputDecoration _inputDeco(String hint, bool isDark, Color headingColor) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? AppColors.darkSurface.withOpacity(0.5) : AppColors.lightBackground,
    hintStyle: TextStyle(color: headingColor.withOpacity(0.3)),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  Future<void> _updateNote() async {
    if (_titleController.text.trim().isEmpty) return;
    setState(() => _isUpdating = true);

    final request = UpdateNoteRequest(
      title: _titleController.text,
      description: _descriptionController.text.trim(),
      visibility: _visibility,
      file: _selectedFile,
    );

    final success = await _controller.updateNote(widget.note.id, request);
    if (mounted) {
      setState(() => _isUpdating = false);
      if (success) Navigator.pop(context, true);
    }
  }

  Future<void> _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notu Sil'),
        content: const Text('Bu notu silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _isUpdating = true);
    final success = await _deleteRepo.deleteNote(widget.note.id);
    if (mounted) {
      setState(() => _isUpdating = false);
      if (success) Navigator.pop(context, 'deleted');
    }
  }
}
