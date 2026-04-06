import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../collection_card.dart';
import '../../pages/collection_detail_page.dart';

class SavedTab extends StatefulWidget {
  final bool isDark;

  const SavedTab({super.key, required this.isDark});

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    final collections = [
      {
        'title': 'Calculus II',
        'count': 12,
        'previews': [
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDMqrWpwxHtUMsB5Xm4qwWP4N95vBltxAX7LEIA8D3-NIoIpKAaVydUOXyMI2DsQqpNyyRNdqEYH69IEazUObA34TQ04vCm2KvRgdkNrF6gTVZeItDUBzBFivxDXg2vnzTeEbggWMc9SG_H0YmK5ZGCMU6YAllCgx9zeRfjkL_cMH97RFIuipJ45Z5I7g-pYzCWf66hHMU06QjekgfidFg7Q1424p8TaLlF8ZKJV56RaY12PfDuxbkRHj2UUPl-USlF_319_0LZ8RvC',
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBrqAgRMB3gVdk_EsaibZ_NtuBTMtCskYYXCNCtMkRTFn6XT7COULwr8et9lODhtfDNEDWqaPNWSuiu-3hj4m6f_kWqJN6WR1U26a2qjfu20_Dh0MKB9aDzikAqen3k0lyJvLaIDrJJesLMmi6KrXAOejMXinKvIy5pgiqPX3702ZPkla2-BuMtgGu_1pgGL1_zc4wEh5oyBjYT7nXWplkA4ZP8ampWrbf66rMeX8elXLdy0mWW0178R6k52fXcTb10lv5lBCAUV3qX',
        ],
        'notes': [
          {
            'title': 'Double Integrals',
            'stats': '12 pages • 2.4 MB',
            'imageUrl':
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDMqrWpwxHtUMsB5Xm4qwWP4N95vBltxAX7LEIA8D3-NIoIpKAaVydUOXyMI2DsQqpNyyRNdqEYH69IEazUObA34TQ04vCm2KvRgdkNrF6gTVZeItDUBzBFivxDXg2vnzTeEbggWMc9SG_H0YmK5ZGCMU6YAllCgx9zeRfjkL_cMH97RFIuipJ45Z5I7g-pYzCWf66hHMU06QjekgfidFg7Q1424p8TaLlF8ZKJV56RaY12PfDuxbkRHj2UUPl-USlF_319_0LZ8RvC',
          },
          {
            'title': 'Polar Coordinates',
            'stats': '8 pages • 1.1 MB',
            'imageUrl':
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBrqAgRMB3gVdk_EsaibZ_NtuBTMtCskYYXCNCtMkRTFn6XT7COULwr8et9lODhtfDNEDWqaPNWSuiu-3hj4m6f_kWqJN6WR1U26a2qjfu20_Dh0MKB9aDzikAqen3k0lyJvLaIDrJJesLMmi6KrXAOejMXinKvIy5pgiqPX3702ZPkla2-BuMtgGu_1pgGL1_zc4wEh5oyBjYT7nXWplkA4ZP8ampWrbf66rMeX8elXLdy0mWW0178R6k52fXcTb10lv5lBCAUV3qX',
          },
        ],
      },
      {
        'title': 'Molecular Biology',
        'count': 8,
        'previews': [
          'https://lh3.googleusercontent.com/aida-public/AB6AXuALMtlTQpbsPwCt7DQUi3hOco7FuzfPMnWzsXe1XwKiWSJGNfFKg7skyi4QYH8NnT_1KJiY2zjdadFO29jCEZsiormnfiBpGK0AGRyYsa6Ihj8g467lUwvb94z-J0WBFBSwf6gBIkofqgP6OAo5Nhybb3_snVdY_o_jmafqr7pKYqtVHUTj7XgN7vzbf0pu-4wQAkCNQroyGGB0By4wNX4ErQwUOFhYnm7pZ3sH2K507w_BuGQbyr7jVtItAEnbZ3FeAAyDSA4Fdn2P',
        ],
        'notes': [
          {
            'title': 'DNA Replication',
            'stats': '15 pages • 3.5 MB',
            'imageUrl':
                'https://lh3.googleusercontent.com/aida-public/AB6AXuALMtlTQpbsPwCt7DQUi3hOco7FuzfPMnWzsXe1XwKiWSJGNfFKg7skyi4QYH8NnT_1KJiY2zjdadFO29jCEZsiormnfiBpGK0AGRyYsa6Ihj8g467lUwvb94z-J0WBFBSwf6gBIkofqgP6OAo5Nhybb3_snVdY_o_jmafqr7pKYqtVHUTj7XgN7vzbf0pu-4wQAkCNQroyGGB0By4wNX4ErQwUOFhYnm7pZ3sH2K507w_BuGQbyr7jVtItAEnbZ3FeAAyDSA4Fdn2P',
          },
        ],
      },
      {
        'title': 'Microeconomics',
        'count': 5,
        'previews': [
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCIeLtKwU6kev5YJ1Mz7Fe-7vJspFlGp1_3gnECvSKjafEVmiaaUTkCXgVhFZ7TlqwrI2XJW2_WBpSoKt7WHwKOdN43eTYUoHkdV0OKyNPhpvathKHAH0sQYNGRe9G1yGStUmyJQiTLKSTmU8EoOHu66K4rG7bp57cCT0_WKm2cPiAUeAMQI5CFEgs6UuaySxl7dexaAQW7c1Yq_7CB6bh2qgQa8cjWjsOWTiYPxlNmEV5bZBCKdjEFZHC7VBNzJusvna6Jcm1XRNJu',
        ],
        'notes': [
          {
            'title': 'Supply and Demand',
            'stats': '20 pages • 4.2 MB',
            'imageUrl':
                'https://lh3.googleusercontent.com/aida-public/AB6AXuCIeLtKwU6kev5YJ1Mz7Fe-7vJspFlGp1_3gnECvSKjafEVmiaaUTkCXgVhFZ7TlqwrI2XJW2_WBpSoKt7WHwKOdN43eTYUoHkdV0OKyNPhpvathKHAH0sQYNGRe9G1yGStUmyJQiTLKSTmU8EoOHu66K4rG7bp57cCT0_WKm2cPiAUeAMQI5CFEgs6UuaySxl7dexaAQW7c1Yq_7CB6bh2qgQa8cjWjsOWTiYPxlNmEV5bZBCKdjEFZHC7VBNzJusvna6Jcm1XRNJu',
          },
        ],
      },
      {
        'title': 'Roman Art',
        'count': 3,
        'previews': <String>[],
        'notes': <Map<String, String>>[],
      },
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Collections',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.create_new_folder_outlined,
                    color: AppColors.lightPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
              ),
              itemCount: collections.length,
              itemBuilder: (context, index) {
                final col = collections[index];
                return CollectionCard(
                  title: col['title'] as String,
                  noteCount: col['count'] as int,
                  previews: col['previews'] as List<String>,
                  isDark: isDark,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CollectionDetailPage(
                          title: col['title'] as String,
                          notes: (col['notes'] as List).cast<Map<String, String>>(),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 120), // Bottom padding for nav bar
          ],
        ),
      ),
    );
  }
}








