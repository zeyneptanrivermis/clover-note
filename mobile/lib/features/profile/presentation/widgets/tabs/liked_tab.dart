import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class LikedTab extends StatefulWidget {
  final bool isDark;

  const LikedTab({super.key, required this.isDark});

  @override
  State<LikedTab> createState() => _LikedTabState();
}

class _LikedTabState extends State<LikedTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120), // Alt nav bar için geniş boşluk
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.68,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              final titles = [
                'Abstract Algebra',
                'Quantum Mechanics',
                'Statistical Methods',
                'Discrete Math Vol 2',
              ];
              final authors = [
                'Prof. Harrison',
                'Dr. Julianne',
                'Alex Chen',
                'Sarah M.',
              ];
              final types = ['STUDY GUIDE', 'LAB NOTES', 'RESEARCH', 'SUMMARY'];
              final icons = [
                Icons.menu_book_rounded,
                Icons.biotech_rounded,
                Icons.description_rounded,
                Icons.article_rounded,
              ];
              final images = [
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDMqrWpwxHtUMsB5Xm4qwWP4N95vBltxAX7LEIA8D3-NIoIpKAaVydUOXyMI2DsQqpNyyRNdqEYH69IEazUObA34TQ04vCm2KvRgdkNrF6gTVZeItDUBzBFivxDXg2vnzTeEbggWMc9SG_H0YmK5ZGCMU6YAllCgx9zeRfjkL_cMH97RFIuipJ45Z5I7g-pYzCWf66hHMU06QjekgfidFg7Q1424p8TaLlF8ZKJV56RaY12PfDuxbkRHj2UUPl-USlF_319_0LZ8RvC',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBrqAgRMB3gVdk_EsaibZ_NtuBTMtCskYYXCNCtMkRTFn6XT7COULwr8et9lODhtfDNEDWqaPNWSuiu-3hj4m6f_kWqJN6WR1U26a2qjfu20_Dh0MKB9aDzikAqen3k0lyJvLaIDrJJesLMmi6KrXAOejMXinKvIy5pgiqPX3702ZPkla2-BuMtgGu_1pgGL1_zc4wEh5oyBjYT7nXWplkA4ZP8ampWrbf66rMeX8elXLdy0mWW0178R6k52fXcTb10lv5lBCAUV3qX',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuALMtlTQpbsPwCt7DQUi3hOco7FuzfPMnWzsXe1XwKiWSJGNfFKg7skyi4QYH8NnT_1KJiY2zjdadFO29jCEZsiormnfiBpGK0AGRyYsa6Ihj8g467lUwvb94z-J0WBFBSwf6gBIkofqgP6OAo5Nhybb3_snVdY_o_jmafqr7pKYqtVHUTj7XgN7vzbf0pu-4wQAkCNQroyGGB0By4wNX4ErQwUOFhYnm7pZ3sH2K507w_BuGQbyr7jVtItAEnbZ3FeAAyDSA4Fdn2P',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuCIeLtKwU6kev5YJ1Mz7Fe-7vJspFlGp1_3gnECvSKjafEVmiaaUTkCXgVhFZ7TlqwrI2XJW2_WBpSoKt7WHwKOdN43eTYUoHkdV0OKyNPhpvathKHAH0sQYNGRe9G1yGStUmyJQiTLKSTmU8EoOHu66K4rG7bp57cCT0_WKm2cPiAUeAMQI5CFEgs6UuaySxl7dexaAQW7c1Yq_7CB6bh2qgQa8cjWjsOWTiYPxlNmEV5bZBCKdjEFZHC7VBNzJusvna6Jcm1XRNJu',
              ];

              return _buildLikedCard(
                title: titles[index],
                author: authors[index],
                type: types[index],
                icon: icons[index],
                imageUrl: images[index],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'SHOWING 4 ITEMS YOU LIKED',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.lightSubtle, // slate-400
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLikedCard({
    required String title,
    required String author,
    required String type,
    required IconData icon,
    required String imageUrl,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(18),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                      opacity: 0.6,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: AppColors.lightPrimary.withOpacity(0.4),
                      size: 40,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      type,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: AppColors.lightHeading,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.pink,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pink.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: AppColors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: widget.isDark ? AppColors.white : AppColors.lightHeading,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'By $author',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}









