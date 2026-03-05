import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/custom_bottom_nav_bar.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../comments/presentation/widgets/comments_bottom_sheet.dart';

class NoteDetailPage extends StatefulWidget {
  final String title;
  final String author;
  final String date;
  final String description;
  final bool isLiked;
  final bool isSaved;
  final String likeCount;
  final bool isHandwritten;

  const NoteDetailPage({
    super.key,
    required this.title,
    required this.author,
    required this.date,
    required this.description,
    this.isLiked = false,
    this.isSaved = false,
    this.likeCount = '248',
    this.isHandwritten = false,
  });

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late bool _isLiked;
  late bool _isSaved;
  int? _selectedMarker;
  bool _isCommenting = false;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked;
    _isSaved = widget.isSaved;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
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
                        const CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuBWIuxplhesC19wbj1z44tQLRPKW5NyVbmab_LhaVEAtzj73h20JX5LBHAKk27KsAXV1Uy89oYDbyJxg-xw1auYqVSEjbW9GW-CudfwN1V1aWOsBP3sP2vO9mfkJccRqUNNZv2jddFPhsyiMBarqT_wLmNZPEMFy5LjiPylaMeTtge1nsSokNPTtIdRTec_IOhuB9OjHCnIv_bit9_Qr5odb91juN_QBv9VqLxEkzrLuJEo3fjBiBYJPIdReo0Mllum0J67vCUuRGA5',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Alex Rivera',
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
                                      text: 'Matematik Topluluğu',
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
                          widget.title,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: isDark
                                ? AppColors.darkHeading
                                : AppColors.lightHeading,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightBody,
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
                            widget.isHandwritten
                                ? 'https://lh3.googleusercontent.com/aida-public/AB6AXuCSoTmcFA4bJnKqmv8MzmN6LIj-Wczq1pTcNAl0gKfG8F27rCpQkkLfSnZBP8LfNVONIAHvDZrpZLGfmqKLDluEPSrr0M2lhRNN9YvU9wrIh7IBzm_DHBc1ml3c-hJwYgS-lRszBbsyqT6kLYQY7dHYdPEMhHoWfn2ZcLfd_aeSe-LpCTQI6muZkRLIDA1YFszJERBT9jHCfUAdkQkXyL-wqWjz3JA-Y-oslvqIxE3b3toTdVXotN-p7qNzHT13D6sYpjX8sxVtW-DX'
                                : 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?q=80&w=1000&auto=format&fit=crop',
                          ),
                          fit: BoxFit.cover,
                          opacity: widget.isHandwritten ? 0.9 : 0.6,
                        ),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Stack(
                        children: [
                          if (widget.isHandwritten) ...[
                            _buildMarker(1, 0.25, 0.25),
                            _buildMarker(2, 0.5, 0.6),
                            _buildMarker(3, 0.75, 0.7),
                          ],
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
                                      color: (isDark ? AppColors.darkSurface : Colors.white).withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.picture_as_pdf,
                                          color: AppColors.lightPrimary,
                                          size: 28,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Kalkulüs_IV_Notları.pdf',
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
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.download,
                                            color: Colors.white,
                                            size: 20,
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
                          widget.likeCount,
                          Colors.redAccent,
                        ),
                        const SizedBox(width: 24),
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const CommentsBottomSheet(),
                            );
                          },
                          child: _buildAction(
                            Icons.chat_bubble,
                            '56',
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
                color: Colors.white,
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
        color: (isDark ? AppColors.darkSurface : Colors.white).withOpacity(0.5),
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
                    Icons.functions,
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
                      'Matematik Topluluğu',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isDark
                            ? AppColors.darkHeading
                            : AppColors.lightHeading,
                      ),
                    ),
                    Text(
                      '12.4b Öğrenci • 250 Çevrimiçi',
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
                      : Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark 
                        ? AppColors.darkBorder.withOpacity(0.3) 
                        : AppColors.lightBorder.withOpacity(0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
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
                              foregroundColor: Colors.white,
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
                      color: isDark ? AppColors.darkSurface : Colors.white,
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

