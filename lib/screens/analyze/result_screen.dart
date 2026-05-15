import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import '../../constants/colors.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  final String originalProblem;

  const ResultScreen({super.key, required this.result, required this.originalProblem});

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
        actions: [
          _buildLangToggle(lp),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: AppColors.primaryGreen.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.psychology_outlined, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        lp.translate('problem_summary'),
                        style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    result['problem_summary'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.5, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ).animate().fadeIn().moveY(begin: 30, end: 0),

            const SizedBox(height: 24),

            _buildSectionHeader(lp.translate('root_cause'), Icons.auto_awesome_mosaic_outlined),
            _buildTextCard(result['root_cause'] ?? '', AppColors.highlightBeige, index: 1),

            _buildSectionHeader(lp.translate('how_to_improve'), Icons.healing_outlined),
            _buildListCard(List<String>.from(result['remedies'] ?? []), AppColors.highlightGreen, index: 2),

            _buildSectionHeader(lp.translate('aushadhiya'), Icons.medication_outlined),
            _buildListCard(List<String>.from(result['aushadhiya'] ?? []), AppColors.highlightRed.withOpacity(0.4), index: 3, icon: Icons.spa_outlined, iconColor: AppColors.accentRed),

            _buildSectionHeader(lp.translate('lifestyle_recs'), Icons.self_improvement_outlined),
            _buildListCard(List<String>.from(result['lifestyle_tips'] ?? []), AppColors.highlightBeige, index: 4),

            const SizedBox(height: 20),

            // Safety Warning
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accentRed.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.report_problem_outlined, color: AppColors.accentRed, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      result['safety_note'] ?? lp.translate('safety_footer'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accentRed),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 800.ms),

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

  Widget _buildLangToggle(LanguageProvider lp) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _buildToggleBtn(lp, 'hi', 'हिंदी'),
          _buildToggleBtn(lp, 'en', 'EN'),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(LanguageProvider lp, String code, String label) {
    bool isSelected = lp.currentLanguage == code;
    return GestureDetector(
      onTap: () => lp.setLanguage(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.black,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
