import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import '../../constants/colors.dart';
import '../../constants/questions.dart';
import '../../services/groq_service.dart';
import 'assessment_result_screen.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  int _currentStep = 0;
  final List<Map<String, dynamic>> _answers = [];
  bool _isGenerating = false;
  bool _isNavigatingBack = false;
  bool _isRecoveringInvalidState = false;

  List<Map<String, dynamic>> _getQuestionsForCurrentLanguage() {
    final language = Provider.of<LanguageProvider>(context, listen: false).currentLanguage;
    return AssessmentQuestions.questions(language);
  }

  int _clampQuestionIndex(int index, int questionCount) {
    if (questionCount <= 0) return 0;
    if (index < 0) return 0;
    if (index >= questionCount) return questionCount - 1;
    return index;
  }

  bool _hasInvalidQuestionState(int questionCount) {
    if (questionCount <= 0) return true;
    return _currentStep < 0 || _currentStep >= questionCount;
  }

  void _navigateToAssessmentHome() {
    if (!mounted) return;
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.pop();
      return;
    }

    if (_currentStep != 0) {
      setState(() {
        _isNavigatingBack = true;
        _currentStep = 0;
      });
    }
  }

  void _recoverFromInvalidQuestionState(int questionCount) {
    if (!mounted || _isRecoveringInvalidState) return;
    _isRecoveringInvalidState = true;

    final safeStep = _clampQuestionIndex(_currentStep, questionCount);
    setState(() {
      _isNavigatingBack = true;
      _currentStep = safeStep;
      if (_answers.length > questionCount) {
        _answers.removeRange(questionCount, _answers.length);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigateToAssessmentHome();
      _isRecoveringInvalidState = false;
    });
  }

  void _goToPreviousQuestion(int questionCount) {
    if (questionCount <= 0) {
      _recoverFromInvalidQuestionState(questionCount);
      return;
    }

    final previousStep = _clampQuestionIndex(_currentStep - 1, questionCount);
    setState(() {
      _isNavigatingBack = true;
      _currentStep = previousStep;
    });
  }

  Future<bool> _onWillPop() async {
    final questions = _getQuestionsForCurrentLanguage();
    if (_hasInvalidQuestionState(questions.length)) {
      _recoverFromInvalidQuestionState(questions.length);
      return false;
    }

    if (_currentStep > 0) {
      _goToPreviousQuestion(questions.length);
      return false;
    }

    return Navigator.of(context).canPop();
  }

  void _handleBackPressed() {
    final questions = _getQuestionsForCurrentLanguage();
    if (_hasInvalidQuestionState(questions.length)) {
      _recoverFromInvalidQuestionState(questions.length);
      return;
    }

    if (_currentStep > 0) {
      _goToPreviousQuestion(questions.length);
      return;
    }

    _navigateToAssessmentHome();
  }

  void _onOptionSelected(Map<String, dynamic> option) {
    final questions = _getQuestionsForCurrentLanguage();
    if (_hasInvalidQuestionState(questions.length)) {
      _recoverFromInvalidQuestionState(questions.length);
      return;
    }

    final safeCurrentStep = _clampQuestionIndex(_currentStep, questions.length);
    setState(() {
      if (_answers.length > safeCurrentStep) {
        _answers[safeCurrentStep] = option;
      } else {
        while (_answers.length < safeCurrentStep) {
          _answers.add(<String, dynamic>{});
        }
        _answers.add(option);
      }
    });
  }

  void _onNext() async {
    final questions = _getQuestionsForCurrentLanguage();
    if (_hasInvalidQuestionState(questions.length)) {
      _recoverFromInvalidQuestionState(questions.length);
      return;
    }

    final safeCurrentStep = _clampQuestionIndex(_currentStep, questions.length);

    if (safeCurrentStep < questions.length - 1) {
      setState(() {
        _isNavigatingBack = false;
        _currentStep = safeCurrentStep + 1;
      });
    } else {
      setState(() => _isGenerating = true);
      final lp = Provider.of<LanguageProvider>(context, listen: false);
      final groq = GroqService();

      try {
        final safeAnswers = List<Map<String, dynamic>>.from(_answers.take(questions.length));
        final result = await groq.generateAssessmentResult(safeAnswers, lp.currentLanguage);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AssessmentResultScreen(result: result),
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
        if (mounted) setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final questions = AssessmentQuestions.questions(lp.currentLanguage);

    if (questions.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _recoverFromInvalidQuestionState(questions.length);
      });
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );
    }

    if (_hasInvalidQuestionState(questions.length)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _recoverFromInvalidQuestionState(questions.length);
      });
    }

    final safeCurrentStep = _clampQuestionIndex(_currentStep, questions.length);
    final currentQuestion = questions[safeCurrentStep];

    final selectedOption = _answers.length > safeCurrentStep ? _answers[safeCurrentStep] : null;
    bool isOptionSelected(Map<String, dynamic> opt) =>
        selectedOption != null && selectedOption['text'] == opt['text'];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.black),
            onPressed: _handleBackPressed,
          ),
          title: Text(
            lp.translate('health_assessment'),
            style: const TextStyle(color: AppColors.black, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // Elegant Progress Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: List.generate(questions.length, (index) {
                  bool isPast = index < safeCurrentStep;
                  bool isCurrent = index == safeCurrentStep;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: isCurrent || isPast ? AppColors.primaryGreen : AppColors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: AnimatedSwitcher(
                  duration: 280.ms,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final beginOffset = _isNavigatingBack ? const Offset(-0.12, 0) : const Offset(0.12, 0);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: beginOffset,
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey<int>(safeCurrentStep),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step ${safeCurrentStep + 1} of ${questions.length}',
                        style: TextStyle(color: AppColors.black.withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentQuestion['question'],
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.black, height: 1.2),
                      ),
                      const SizedBox(height: 32),

                      // Options
                      ...(currentQuestion['options'] as List).map((option) {
                        final optionMap = Map<String, dynamic>.from(option as Map);
                        bool isSelected = isOptionSelected(optionMap);
                        return GestureDetector(
                          onTap: () => _onOptionSelected(optionMap),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryGreen : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected ? AppColors.primaryGreen : AppColors.black.withOpacity(0.05),
                              ),
                              boxShadow: [
                                BoxShadow(color: AppColors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        optionMap['text'],
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? Colors.white : AppColors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        optionMap['desc'],
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isSelected ? Colors.white70 : AppColors.black.withOpacity(0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: 24,
                                  width: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? Colors.white : AppColors.black.withOpacity(0.2),
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                                      : null,
                                ),
                              ],
                            ),
                          ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.02, 1.02), duration: 200.ms),
                        );
                      }).toList(),

                      const SizedBox(height: 20),

                      // Tip Box
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.highlightBeige.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.black.withOpacity(0.03)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lightbulb_outline, color: AppColors.black, size: 24),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                lp.translate('assessment_tip'),
                                style: TextStyle(fontSize: 14, color: AppColors.black.withOpacity(0.7), fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomSheet: Container(
          padding: const EdgeInsets.all(24),
          color: AppColors.background,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedOption == null || _isGenerating ? null : _onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                disabledBackgroundColor: AppColors.black.withOpacity(0.1),
              ),
              child: _isGenerating
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          safeCurrentStep == questions.length - 1 ? lp.translate('analyze_button') : lp.translate('next_question'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
