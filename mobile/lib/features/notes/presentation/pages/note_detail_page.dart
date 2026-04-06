import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../comments/presentation/widgets/comments_bottom_sheet.dart';
<<<<<<< Updated upstream
import '../../domain/entities/note_entity.dart';
import '../providers/note_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  final String? noteId;
  final NoteEntity? noteEntity;
  
  // Legacy support for other callers if needed, or we can just use entity
  final String? title;
  final String? author;
  final String? date;
  final String? description;
  final String? likeCount;
  final bool? isHandwritten;

  const NoteDetailPage({
    super.key,
    this.noteId,
    this.noteEntity,
    this.title,
    this.author,
    this.date,
    this.description,
    this.likeCount,
    this.isHandwritten,
=======
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/repositories/note_repository.dart';
import '../../data/models/note_list_item.dart';
import 'package:intl/intl.dart';

class NoteDetailPage extends StatefulWidget {
  final String title;
  final String author;
  final String date;
  final String description;
  final bool isLiked;
  final bool isSaved;
  final String? likeCount;
  final bool isHandwritten;
  final String noteId;

  final String? repositoryName;
  final String? authorAvatarUrl;

  const NoteDetailPage({
    super.key,
    required this.title,
    required this.author,
    required this.date,
    required this.description,
    this.repositoryName,
    this.authorAvatarUrl,
    this.isLiked = false,
    this.isSaved = false,
    this.likeCount = '0',
    this.isHandwritten = false,
    required this.noteId,
>>>>>>> Stashed changes
  });

  @override
  ConsumerState<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  late bool _isLiked;
  late bool _isSaved;
  int? _selectedMarker;
  bool _isCommenting = false;
  final TextEditingController _commentController = TextEditingController();
  final INoteRepository _noteRepository = NoteRepositoryImpl();
  
  String? _fetchedTitle;
  String? _fetchedAuthor;
  String? _fetchedDescription;
  String? _fetchedDate;
  String? _fetchedAuthorAvatar;
  String? _fetchedRepoName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
<<<<<<< Updated upstream
    _isLiked = false; // Mock for now
    _isSaved = false; // Mock for now
    
    if (widget.noteEntity == null && widget.noteId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(noteProvider.notifier).fetchNoteById(widget.noteId!);
      });
    }
  }

  Future<void> _openNoteFile() async {
    final note = widget.noteEntity ?? ref.read(noteProvider).selectedNote;
    if (note == null) return;

    final url = Uri.parse(note.fileUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
=======
    _isLiked = widget.isLiked;
    _isSaved = widget.isSaved;

    _fetchedTitle = widget.title;
    _fetchedAuthor = widget.author;
    _fetchedDescription = widget.description;
    _fetchedDate = widget.date;
    _fetchedAuthorAvatar = widget.authorAvatarUrl;
    _fetchedRepoName = widget.repositoryName;

    _loadNoteDetails();
  }

  Future<void> _loadNoteDetails() async {
    try {
      final note = await _noteRepository.getNoteById(widget.noteId);
      if (note != null && mounted) {
        setState(() {
          _fetchedTitle = note.title;
          _fetchedAuthor = note.creatorName;
          _fetchedDescription = note.description;
          _fetchedDate = DateFormat('dd MMM yyyy').format(note.createdAt);
          _fetchedAuthorAvatar = note.creatorAvatarUrl;
          _fetchedRepoName = note.universityName;
          _isLiked = note.isLiked;
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
>>>>>>> Stashed changes
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final noteState = ref.watch(noteProvider);
    final note = widget.noteEntity ?? noteState.selectedNote;

    if (noteState.isLoading && note == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Not bilgisi yüklenemedi.')),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: CustomAppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 220),
            child: Column(
              children: [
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
                  color: isDark
                      ? AppColors.darkBorder.withOpacity(0.5)
                      : AppColors.lightBorder.withOpacity(0.5),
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
                          backgroundImage: NetworkImage(
                            _fetchedAuthorAvatar ?? 'https://i.pravatar.cc/150?u=$_fetchedAuthor',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _fetchedAuthor ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark
                                      ? AppColors.darkHeading
                                      : AppColors.lightHeading,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  text: 'şurada: ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? AppColors.darkSubtle
                                        : AppColors.lightSubtle,
                                  ),
                                  children: [
                                    TextSpan(
<<<<<<< Updated upstream
                                      text: 'Matematik Topluluğu',
=======
                                      text: _fetchedRepoName ?? 'Genel Topluluk',
>>>>>>> Stashed changes
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.darkPrimary
                                            : AppColors.lightPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (isDark
                                        ? AppColors.darkPrimary
                                        : AppColors.lightPrimary)
                                    .withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'NOT',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.lightPrimary,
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
                        Text(
<<<<<<< Updated upstream
                          note.title,
=======
                          _fetchedTitle ?? '',
>>>>>>> Stashed changes
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.white : AppColors.lightHeading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
<<<<<<< Updated upstream
                          note.description ?? '',
=======
                          _fetchedDescription ?? '',
>>>>>>> Stashed changes
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // PDF Preview
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      height: 400,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(24),
                        image: DecorationImage(
                          image: NetworkImage(
                            note.fileUrl.contains('.pdf')
                                ? 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?q=80&w=1000&auto=format&fit=crop'
                                : note.fileUrl,
                          ),
                          fit: BoxFit.cover,
                          opacity: 0.6,
                        ),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Stack(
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
                                        Icon(Icons.picture_as_pdf, color: AppColors.lightPrimary,
                                          size: 28,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
<<<<<<< Updated upstream
                                            note.title,
=======
                                            '${(_fetchedTitle ?? "Not").replaceAll(" ", "_")}.pdf',
>>>>>>> Stashed changes
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.zoom_in, size: 20),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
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
                                            child: const Icon(
                                              Icons.open_in_new,
                                              color: AppColors.white,
                                              size: 20,
                                            ),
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
                  ),

                  // Actions Footer
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Row(
                      children: [
                        _buildAction(
                          Icons.favorite,
<<<<<<< Updated upstream
                          '${note.likeCount}',
=======
                          widget.likeCount ?? '0',
>>>>>>> Stashed changes
                          Colors.redAccent,
                        ),
                        const SizedBox(width: 24),
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: AppColors.transparent,
                              builder: (context) => const CommentsBottomSheet(),
                            );
                          },
                          child: _buildAction(
                            Icons.chat_bubble,
<<<<<<< Updated upstream
                            '${note.commentCount}',
=======
                            '0',
>>>>>>> Stashed changes
                            isDark
                                ? AppColors.darkPrimary
                                : AppColors.lightPrimary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.share_outlined,
                          color: isDark
                              ? AppColors.darkSubtle
                              : AppColors.lightSubtle,
                          size: 22,
                        ),
                        const SizedBox(width: 20),
                        Icon(
                          Icons.bookmark_outline,
                          color: isDark
                              ? AppColors.darkSubtle
                              : AppColors.lightSubtle,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // About Community Section
            _buildAboutCommunity(isDark),

            // Comments Section
            _buildCommentsSection(isDark),
          ],
        ),
      ),
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: CustomBottomNavBar(
          currentIndex: 0,
          isHubOpen: false,
          onTap: (index) {
            Navigator.popUntil(context, (route) => route.isFirst);
            MainWrapper.globalKey.currentState?.switchToTab(index);
          },
          onAddTap: () {
            Navigator.popUntil(context, (route) => route.isFirst);
            MainWrapper.globalKey.currentState?.openHub();
          },
        ),
      ),
    ],
  ),
);
}

  Widget _buildMarker(int number, double top, double left) {
    final isSelected = _selectedMarker == number;
    final primaryColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkPrimary
        : AppColors.lightPrimary;

    return Positioned(
      top: 400 * top,
      left: 350 * left, // Approximate width
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMarker = isSelected ? null : number;
          });
        },
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(isSelected ? 0.8 : 0.3),
            shape: BoxShape.circle,
            border: Border.all(color: primaryColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color.withOpacity(0.8), size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutCommunity(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : AppColors.white).withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withOpacity(0.3)
              : AppColors.lightBorder.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOPLULUK HAKKINDA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
              ),
              Text(
                'Hepsini Gör',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimary
                      : AppColors.lightPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color:
                      (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    Icons.groups_rounded,
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.lightPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
<<<<<<< Updated upstream
                      'Matematik Topluluğu',
=======
                      _fetchedRepoName ?? 'Topluluk',
>>>>>>> Stashed changes
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isDark
                            ? AppColors.darkHeading
                            : AppColors.lightHeading,
                      ),
                    ),
                    Text(
<<<<<<< Updated upstream
                      '12.4b Öğrenci • 250 Çevrimiçi',
=======
                      'Detaylar için tıklayın',
>>>>>>> Stashed changes
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkSubtle
                            : AppColors.lightSubtle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Yorumlar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isDark
                      ? AppColors.darkHeading
                      : AppColors.lightHeading,
                ),
              ),
              Text(
                'Sırala: En Yeni',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkPrimary
                      : AppColors.lightPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Henüz yorum yapılmamış.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 20),
          
          // Minimalist Inline Comment Button / Input Box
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
                        Icon(
                          Icons.add_comment_rounded,
                          size: 18,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        ),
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
                    color: isDark 
                      ? AppColors.darkSurface.withOpacity(0.9) 
                      : AppColors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark 
                        ? AppColors.darkBorder.withOpacity(0.3) 
                        : AppColors.lightBorder.withOpacity(0.3),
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
                      if (_selectedMarker != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Marker #$_selectedMarker',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      TextField(
                        controller: _commentController,
                        maxLines: null,
                        minLines: 1,
                        focusNode: FocusNode()..requestFocus(),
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
                            color: isDark 
                              ? AppColors.darkSubtle.withOpacity(0.5) 
                              : AppColors.lightSubtle.withOpacity(0.5),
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
                            child: const Text(
                              'Vazgeç',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              if (_commentController.text.trim().isNotEmpty) {
                                setState(() {
                                  _isCommenting = false;
                                  _commentController.clear();
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Paylaş',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          ),
<<<<<<< Updated upstream
          
          const SizedBox(height: 24),
          _buildCommentItem(
            isDark: isDark,
            userName: 'Jordan Smith',
            content:
                "Paylaştığın için teşekkürler! Bunlar ders slaytlarından çok daha net.",
            time: '15dk önce',
            markerRef: '4. Satır için',
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: _buildCommentItem(
              isDark: isDark,
              userName: 'Alex Rivera',
              content:
                  "Yardımcı olmasına sevindim! Yarın 5. Haftayı paylaşacağım.",
              time: '8dk önce',
              isOP: true,
            ),
          ),
          const SizedBox(height: 20),
          _buildCommentItem(
            isDark: isDark,
            userName: 'Zeynep Yılmaz',
            content:
                "Bu kısımdaki türev alma adımını tam anlayamadım, tekrar bakar mısın?",
            time: '20dk önce',
            markerRef: 'Grafik üzerine',
          ),
=======
>>>>>>> Stashed changes
        ],
      ),
    );
  }

  Widget _buildCommentItem({
    required bool isDark,
    required String userName,
    required String content,
    required String time,
    bool isOP = false,
    String? markerRef,
  }) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=$userName',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.white,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder.withOpacity(0.3)
                            : AppColors.lightBorder.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.darkHeading
                                    : AppColors.lightHeading,
                              ),
                            ),
                            if (isOP) ...[
                              const SizedBox(width: 6),
                              Text(
                                'OP',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.lightPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (markerRef != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              markerRef,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          content,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Yanıtla',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}










