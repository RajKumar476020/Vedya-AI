import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import '../../constants/colors.dart';
import '../../services/groq_service.dart';
import 'result_screen.dart';

class AnalyzeScreen extends StatefulWidget {
  const AnalyzeScreen({super.key});

  @override
  State<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  void _onAnalyze() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final groq = GroqService();

    try {
      final result = await groq.analyzeProblem(_controller.text, lp.currentLanguage);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(result: result, originalProblem: _controller.text),
          ),
        );
      }
    } on NetworkException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to connect to Vedya AI right now. Please try again.'),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lp.translate('analyze_title'),
                        style: const TextStyle(
                          fontSize: 28, 
                          fontWeight: FontWeight.w900, 
                          color: AppColors.black,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lp.translate('tagline'),
                        style: TextStyle(fontSize: 14, color: AppColors.black.withOpacity(0.5), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  _buildHeaderIcon(),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // Animated Illustration Area
              Center(
                child: Container(
                  height: 180,
                  width: 180,
                  decoration: BoxDecoration(
                    color: AppColors.highlightGreen.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset('assets/images/splash_main.png', height: 120),
                  ),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                 .moveY(begin: -10, end: 10, duration: 2000.ms, curve: Curves.easeInOut),
              ),
              
              const SizedBox(height: 40),
              
              Text(
                lp.translate('describe_problem'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.black),
              ),
              const SizedBox(height: 16),
              
              // Premium Input Area
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(color: AppColors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                  border: Border.all(color: AppColors.black.withOpacity(0.05)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: _controller,
                      maxLines: 6,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: lp.translate('problem_placeholder'),
                        hintStyle: TextStyle(color: AppColors.black.withOpacity(0.3), fontSize: 15),
                      ),
                      style: const TextStyle(fontSize: 16, color: AppColors.black, height: 1.5),
                      onChanged: (v) => setState(() {}),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${_controller.text.length}/500',
                          style: TextStyle(color: AppColors.black.withOpacity(0.3), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Custom Action Button
              GestureDetector(
                onTap: _isLoading ? null : _onAnalyze,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: _controller.text.isEmpty ? AppColors.black.withOpacity(0.1) : AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: _controller.text.isEmpty ? [] : [
                      BoxShadow(color: AppColors.primaryGreen.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: _isLoading 
                    ? const Center(child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.bolt, color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            lp.translate('analyze_button'),
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Safety Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.highlightBeige.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security, color: AppColors.black, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        lp.translate('safety_note'),
                        style: TextStyle(fontSize: 13, color: AppColors.black.withOpacity(0.6), fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentRed.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.local_florist, color: AppColors.accentRed),
    );
  }
}
