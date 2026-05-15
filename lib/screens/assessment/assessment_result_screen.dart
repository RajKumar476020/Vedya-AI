import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import '../../constants/colors.dart';

class AssessmentResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;

  const AssessmentResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          lp.translate('result_title'),
          style: const TextStyle(color: AppColors.black, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: AppColors.primaryGreen.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_pin, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    lp.translate('body_type'),
                    style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    result['body_type'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${lp.translate('dominant_dosha')}: ${result['dominant_dosha'] ?? ''}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ).animate().fadeIn().scale(),

            const SizedBox(height: 30),

            _buildSectionHeader('Profile Description', Icons.description_outlined),
            _buildTextCard(result['description'] ?? '', AppColors.highlightBeige, index: 1),

            _buildSectionHeader(lp.translate('possible_issues'), Icons.warning_amber_outlined),
            _buildListCard(List<String>.from(result['imbalances'] ?? []), AppColors.highlightBeige, index: 2, icon: Icons.error_outline, iconColor: AppColors.accentRed),

            _buildSectionHeader('Dietary Guidance', Icons.restaurant_outlined),
            _buildDietCard(result['dietary_guidance'] ?? {}, index: 3),

            _buildSectionHeader(lp.translate('aushadhiya'), Icons.spa_outlined),
            _buildListCard(List<String>.from(result['aushadhiya'] ?? []), AppColors.highlightGreen, index: 4, icon: Icons.healing, iconColor: AppColors.primaryGreen),

            _buildSectionHeader('Wellness Habits', Icons.self_improvement_outlined),
            _buildListCard(List<String>.from(result['wellness_habits'] ?? []), AppColors.highlightBeige, index: 5),

            const SizedBox(height: 30),
            
            // Safety
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accentRed.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.accentRed, size: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      result['safety_note'] ?? lp.translate('safety_footer'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accentRed),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 1000.ms),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.black.withOpacity(0.6)),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12, 
              fontWeight: FontWeight.w900, 
              letterSpacing: 1.5,
              color: AppColors.black.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextCard(String text, Color bgColor, {required int index}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.black.withOpacity(0.05)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, color: AppColors.black, height: 1.6),
      ),
    ).animate().fadeIn(delay: (index * 150).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildListCard(List<String> items, Color bgColor, {required int index, IconData icon = Icons.check_circle_outline, Color iconColor = AppColors.primaryGreen}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.black.withOpacity(0.05)),
      ),
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(fontSize: 15, color: AppColors.black, height: 1.5),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    ).animate().fadeIn(delay: (index * 150).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildDietCard(Map<String, dynamic> diet, {required int index}) {
    final suit = List<String>.from(diet['suit'] ?? []);
    final avoid = List<String>.from(diet['avoid'] ?? []);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recommended Foods', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suit.map((item) => Chip(
              label: Text(item, style: const TextStyle(fontSize: 12, color: AppColors.primaryGreen)),
              backgroundColor: AppColors.highlightGreen.withOpacity(0.5),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            )).toList(),
          ),
          const SizedBox(height: 20),
          const Text('Foods to Reduce', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentRed)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: avoid.map((item) => Chip(
              label: Text(item, style: const TextStyle(fontSize: 12, color: AppColors.accentRed)),
              backgroundColor: AppColors.highlightRed.withOpacity(0.5),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            )).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 150).ms).slideX(begin: 0.1, end: 0);
  }
}
