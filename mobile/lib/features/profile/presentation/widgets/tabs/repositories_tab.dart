import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class RepositoriesTab extends StatefulWidget {
  final bool isDark;

  const RepositoriesTab({super.key, required this.isDark});

  @override
  State<RepositoriesTab> createState() => _RepositoriesTabState();
}

class _RepositoriesTabState extends State<RepositoriesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Public Repositories',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: widget.isDark ? AppColors.white : AppColors.lightHeading,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle, size: 18),
                  label: const Text('Create Repository'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: const Color(0xFF475569), // slate-600
                    elevation: 2,
                    shadowColor: AppColors.black.withOpacity(0.1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.lightSurface),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRepoCard(
              title: 'Algebraic Topology 2024',
              description: 'Core research materials and lecture synthesis for Advanced Topology.',
              notes: '42 Notes',
              stars: '128',
              contributorCount: 4,
            ),
            const SizedBox(height: 12),
            _buildRepoCard(
              title: 'Quantum Computation Notes',
              description: 'Collaboration on quantum logic gates and circuit design.',
              notes: '18 Notes',
              stars: '56',
              contributorCount: 1,
            ),
            const SizedBox(height: 12),
            _buildRepoCard(
              title: 'Graduate Math Seminar',
              description: 'Shared resources from the Fall 2023 math seminar series.',
              notes: '105 Notes',
              stars: '312',
              contributorCount: 12,
            ),
            const SizedBox(height: 120), // Bottom padding for nav bar
          ],
        ),
      ),
    );
  }

  Widget _buildRepoCard({
    required String title,
    required String description,
    required String notes,
    required String stars,
    required int contributorCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: widget.isDark
                                ? AppColors.white
                                : AppColors.lightHeading,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5), // emerald-50
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD1FAE5)),
                          ),
                          child: const Text(
                            'PUBLIC',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.lightSubtle,
                        height: 1.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildRepoStat(Icons.description_outlined, notes),
                  const SizedBox(width: 16),
                  _buildRepoStat(Icons.star_outline, stars),
                ],
              ),
              _buildContributors(contributorCount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRepoStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lightSubtle, size: 18),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }

  Widget _buildContributors(int count) {
    return SizedBox(
      height: 24,
      width: 60,
      child: Stack(
        children: [
          _buildCircleAvatar(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBa7wbdv2L7x_DyLIcYan9lG7nahQdC9xhx2_WrDmwQQaYsCpxDWcME_0Vg99bXPL2fHHOucuWfpKSPjG2BabIgDtFpQI-_miyYb2oAKDto-N_7vduRcSMqNfXzdykeL25BDRqIUHNtrCLvwoTIzRPvfNBcXzlRmLUwXenjHEuF-cljpqTj7XiFv8Ij7qQM72olFqG6Wm1tQ0Ls5xrT8wtwYiCn4dKwGVunK8f826Rrpy0GloI5IjTJoG3_hjOjuKHVGjqSogGCP73O',
            0,
          ),
          if (count > 1)
            _buildCircleAvatar(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDToGDK5-zwTN0_XmrdgATtZkbVvkj7dLWZJAotaWSAN2oSCtWb38rN33HeifzH8_74I1YFnZphChxtCFRx7r9p8W2RRSubauSfEiSyi0owv6JDHBggONxyx3MG31qOOjjks7RLSAJHzalCVOGI4csd14u5J4O40WVy12QTZhyKi8UnFMEoOrXMtSBKhvnNEJ_GKLlaqlrxvsq4MWcvzdnQXIBV5IrsvJX6FnrkWYrs3Fvx8vGSCTMfs1WgiUF5PHYxoeYtD6xqKro8',
              14,
            ),
          if (count > 2)
            _buildCircleAvatar(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuB4Lpg01fpi2NRiN_l9f7JOR7mn_1faAaO6zFLvbrfJrcW3fkxiuciw8m2eGQv2vHfOImdnfoAq50a6uCgYATGp8XxqcBVTr9Kr91nJJlzzrgv7ierWzAdVHVQj02S7Vqq0ZeUhA_JwJssqUDjUW-SKcAf5BrzHxTZGbvIlREHntJLQLUYmzWhpG2apoSaRGZs4h7CNztOKu8J4E3CFoh-WOyFrDICP99a2VQvmUnOaTHM_i-a5nDHHpqWZDJYMzmNbKVV_x0pt5Zqm',
              28,
            ),
          if (count > 3)
            Positioned(
              left: 42,
              child: Container(
                height: 24,
                width: 24,
                decoration: BoxDecoration(
                  color: AppColors.lightSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
                child: Center(
                  child: Text(
                    '+${count - 3}',
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: AppColors.lightSubtle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCircleAvatar(String url, double left) {
    return Positioned(
      left: left,
      child: Container(
        height: 24,
        width: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 2),
          image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
        ),
      ),
    );
  }
}









