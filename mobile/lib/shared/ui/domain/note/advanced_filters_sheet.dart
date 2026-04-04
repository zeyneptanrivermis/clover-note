import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class AdvancedFiltersSheet extends StatefulWidget {
  const AdvancedFiltersSheet({super.key});

  @override
  State<AdvancedFiltersSheet> createState() => _AdvancedFiltersSheetState();
}

class _AdvancedFiltersSheetState extends State<AdvancedFiltersSheet> {
  final List<String> _contentTypes = ['Notlar', 'Depolar', 'KullanÄ±cÄ±', 'Anket'];
  final List<String> _selectedContentTypes = ['Notlar'];
  String _selectedDateRange = 'Hafta';
  double _minLikes = 120;
  double _minViews = 1500;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'GeliÅŸmiÅŸ Filtreler',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightHeading,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.lightSubtle,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.lightSurface),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(Icons.category_outlined, 'Ä°Ã‡ERÄ°K TÃœRÃœ'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _contentTypes.map((type) {
                      final isSelected = _selectedContentTypes.contains(type);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedContentTypes.remove(type);
                            } else {
                              _selectedContentTypes.add(type);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.lightPrimary
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.lightPrimary
                                  : AppColors.lightBorder,
                            ),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.lightSubtle,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader(Icons.school_outlined, 'ÃœNÄ°VERSÄ°TE'),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Ãœniversite Ara...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.lightSubtle,
                        ),
                        suffixIcon: Icon(
                          Icons.expand_more,
                          color: AppColors.lightSubtle,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    Icons.calendar_today_outlined,
                    'TARÄ°H ARALIÄI',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.lightBorder.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: ['BugÃ¼n', 'Hafta', 'Ay'].map((range) {
                        final isSelected = _selectedDateRange == range;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedDateRange = range),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.black.withOpacity(0.05),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                range,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.lightPrimary
                                      : AppColors.lightSubtle,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader(Icons.trending_up_outlined, 'POPÃœLERLÄ°K'),
                  const SizedBox(height: 24),
                  _buildSliderSection(
                    'Min. BeÄŸeni',
                    _minLikes,
                    1000,
                    '$_minLikes+',
                    (val) {
                      setState(() => _minLikes = val);
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildSliderSection(
                    'Min. GÃ¶rÃ¼ntÃ¼lenme',
                    _minViews,
                    10000,
                    '${(_minViews / 1000).toStringAsFixed(1)}k+',
                    (val) {
                      setState(() => _minViews = val);
                    },
                  ),

                  const SizedBox(height: 100), // Space for footer
                ],
              ),
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: Colors.grey[100]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedContentTypes.clear();
                        _selectedContentTypes.add('Notlar');
                        _selectedDateRange = 'Hafta';
                        _minLikes = 120;
                        _minViews = 1500;
                      });
                    },
                    child: const Text(
                      'SÄ±fÄ±rla',
                      style: TextStyle(
                        color: AppColors.lightSubtle,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.lightPrimary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: AppColors.lightPrimary.withOpacity(0.4),
                    ),
                    child: const Text(
                      'Filtreleri Uygula',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.lightSubtle),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.lightSubtle,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildSliderSection(
    String label,
    double value,
    double max,
    String displayValue,
    Function(double) onChanged,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.lightBody,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.lightPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                displayValue,
                style: const TextStyle(
                  color: AppColors.lightPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.lightPrimary,
            inactiveTrackColor: AppColors.lightBorder,
            thumbColor: AppColors.white,
            overlayColor: AppColors.lightPrimary.withOpacity(0.1),
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 10,
              elevation: 4,
            ),
            trackHeight: 6,
          ),
          child: Slider(value: value, min: 0, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}











