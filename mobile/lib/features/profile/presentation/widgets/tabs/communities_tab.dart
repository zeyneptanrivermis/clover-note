import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../community/presentation/pages/community_hub_page.dart';

class CommunitiesTab extends StatefulWidget {
  final bool isDark;

  const CommunitiesTab({super.key, required this.isDark});

  @override
  State<CommunitiesTab> createState() => _CommunitiesTabState();
}

class _CommunitiesTabState extends State<CommunitiesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          final titles = [
            'Topology Nerds',
            'Applied Math',
            'Physics Enthusiasts',
            'Graduate Thesis',
            'Abstract Algebra',
            'Real Analysis',
          ];
          final roles = [
            'MODERATOR',
            'MEMBER',
            'MEMBER',
            'MODERATOR',
            'MEMBER',
            'MEMBER',
          ];
          final counts = ['1.2k', '850', '4.5k', '210', '342', '1.1k'];
          final tintColors = [
            const Color(0xFFEEF2FF), // indigo
            const Color(0xFFECFDF5), // emerald
            const Color(0xFFFFFBEB), // amber
            const Color(0xFFFFF1F2), // rose
            const Color(0xFFEFF6FF), // blue
            const Color(0xFFF5F3FF), // violet
          ];
          final textColors = [
            const Color(0xFF4F46E5),
            const Color(0xFF059669),
            const Color(0xFFD97706),
            const Color(0xFFE11D48),
            AppColors.lightPrimary,
            const Color(0xFF7C3AED),
          ];
          final images = [
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDMqrWpwxHtUMsB5Xm4qwWP4N95vBltxAX7LEIA8D3-NIoIpKAaVydUOXyMI2DsQqpNyyRNdqEYH69IEazUObA34TQ04vCm2KvRgdkNrF6gTVZeItDUBzBFivxDXg2vnzTeEbggWMc9SG_H0YmK5ZGCMU6YAllCgx9zeRfjkL_cMH97RFIuipJ45Z5I7g-pYzCWf66hHMU06QjekgfidFg7Q1424p8TaLlF8ZKJV56RaY12PfDuxbkRHj2UUPl-USlF_319_0LZ8RvC',
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBrqAgRMB3gVdk_EsaibZ_NtuBTMtCskYYXCNCtMkRTFn6XT7COULwr8et9lODhtfDNEDWqaPNWSuiu-3hj4m6f_kWqJN6WR1U26a2qjfu20_Dh0MKB9aDzikAqen3k0lyJvLaIDrJJesLMmi6KrXAOejMXinKvIy5pgiqPX3702ZPkla2-BuMtgGu_1pgGL1_zc4wEh5oyBjYT7nXWplkA4ZP8ampWrbf66rMeX8elXLdy0mWW0178R6k52fXcTb10lv5lBCAUV3qX',
            'https://lh3.googleusercontent.com/aida-public/AB6AXuALMtlTQpbsPwCt7DQUi3hOco7FuzfPMnWzsXe1XwKiWSJGNfFKg7skyi4QYH8NnT_1KJiY2zjdadFO29jCEZsiormnfiBpGK0AGRyYsa6Ihj8g467lUwvb94z-J0WBFBSwf6gBIkofqgP6OAo5Nhybb3_snVdY_o_jmafqr7pKYqtVHUTj7XgN7vzbf0pu-4wQAkCNQroyGGB0By4wNX4ErQwUOFhYnm7pZ3sH2K507w_BuGQbyr7jVtItAEnbZ3FeAAyDSA4Fdn2P',
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCIeLtKwU6kev5YJ1Mz7Fe-7vJspFlGp1_3gnECvSKjafEVmiaaUTkCXgVhFZ7TlqwrI2XJW2_WBpSoKt7WHwKOdN43eTYUoHkdV0OKyNPhpvathKHAH0sQYNGRe9G1yGStUmyJQiTLKSTmU8EoOHu66K4rG7bp57cCT0_WKm2cPiAUeAMQI5CFEgs6UuaySxl7dexaAQW7c1Yq_7CB6bh2qgQa8cjWjsOWTiYPxlNmEV5bZBCKdjEFZHC7VBNzJusvna6Jcm1XRNJu',
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDuaulSngO5PMGPYY_CLokgsYaB-JQqUr-E4HlNSVeemN_OVTO_YYiXLzrztFewFHwFjULKr8YqXTw3HlHufyCjamdxpvzUl9YXq10JRusgJSm9uvuOwAm1SY6yID8Sk_R-jiCobhbpmBxZuEPTaNkqnB-VTDwOJbYxYJq6y1tvPfli2i3qLjJ1_zzKZ2f_So3qmdyzJsEp1T8QyVDwYgCWmonsXAzPLtR2dwmPePMLRw7BZeF-MtgEb2HfOuiOhaogwLLSvHCIynGT',
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBod6MQgM10IcS9zMnAxI3MJoAWbhTclR0UXgBhFFZzbI1jX4S9kwMLPwmoxBptR828A5YIji51-PQHKZpEKAj1zw9mjwrIBk-1OQu5OLHBcj-QViMQcIWzElFesniwuOKGJrcC4PsxGYU_zPhIeloA4QjCi2iBaYGEi-1ahCZMbKUJyYHkQkLLPBG6wqwKT-_Ml0ybkoEapEN5dgSwBTz6VuYpyJw1GuBwOZUE5BN2MYmOr7dy2zpcrxIuc5O4cZlUcq7fct1S21w4',
          ];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CommunityHubPage(
                    communityName: titles[index],
                    communityImage: images[index],
                  ),
                ),
              );
            },
            child: _buildCommunityCard(
              title: titles[index],
              role: roles[index],
              members: counts[index],
              bgColor: tintColors[index],
              textColor: textColors[index],
              imageUrl: images[index],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommunityCard({
    required String title,
    required String role,
    required String members,
    required Color bgColor,
    required Color textColor,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: widget.isDark ? textColor.withOpacity(0.1) : bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              role,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: widget.isDark ? AppColors.white : AppColors.lightHeading,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '$members MEMBERS',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}









