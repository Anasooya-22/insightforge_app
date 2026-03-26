import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class SurveyScreen extends StatefulWidget {
  final Task task;
  final VoidCallback onComplete;

  const SurveyScreen({
    super.key,
    required this.task,
    required this.onComplete,
  });

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  List<Question> _questions = [];
  final Map<int, dynamic> _answers = {};
  int _currentIndex = 0;
  bool _loading = true;
  bool _submitting = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final questions = await ApiService.getQuestions(widget.task.studyId);
    if (mounted) {
      setState(() {
        _questions = questions;
        _loading = false;
      });
    }
  }

  Question get _current => _questions[_currentIndex];
  bool get _isLast => _currentIndex == _questions.length - 1;
  double get _progress => _questions.isEmpty ? 0 : (_currentIndex + 1) / _questions.length;
  bool get _hasAnswer => _answers.containsKey(_currentIndex) && _answers[_currentIndex] != null;

  Future<void> _nextOrSubmit() async {
    if (!_hasAnswer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer this question to continue'),
          backgroundColor: AppColors.accent,
        ),
      );
      return;
    }

    if (!_isLast) {
      setState(() => _currentIndex++);
      return;
    }

    // Submit all responses
    setState(() => _submitting = true);
    final userId = await ApiService.getUserId() ?? '';

    bool allOk = true;
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final answer = _answers[i]?.toString() ?? '';
      final ok = await ApiService.submitResponse(
        SurveyResponse(questionId: q.id, userId: userId, answer: answer),
      );
      if (!ok) allOk = false;
    }

    if (mounted) {
      setState(() {
        _submitting = false;
        _completed = true;
      });
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.brand,
          leading: const BackButton(color: Colors.white),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    if (_completed) return _SuccessScreen(task: widget.task);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // ── Survey Header ──
          Container(
            color: AppColors.brand,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_back_ios, size: 14, color: Colors.white54),
                      Text(
                        'Back to Tasks',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.55),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.task.title,
                  style: GoogleFonts.syne(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Reward: ₹${widget.task.rewardAmount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.45),
                  ),
                ),
                const SizedBox(height: 12),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                    minHeight: 3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Question ${_currentIndex + 1} of ${_questions.length}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.45),
                  ),
                ),
              ],
            ),
          ),

          // ── Question Body ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUESTION ${_currentIndex + 1}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _current.questionText,
                    style: GoogleFonts.syne(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Answer Input ──
                  if (_current.questionType == QuestionType.mcq)
                    _McqInput(
                      options: _current.options,
                      selected: _answers[_currentIndex] as int?,
                      onSelect: (i) => setState(() => _answers[_currentIndex] = i),
                    )
                  else if (_current.questionType == QuestionType.text)
                    _TextInput(
                      initial: _answers[_currentIndex] as String?,
                      onChanged: (v) => _answers[_currentIndex] = v,
                    )
                  else if (_current.questionType == QuestionType.rating)
                    _RatingInput(
                      selected: _answers[_currentIndex] as int?,
                      onSelect: (v) => setState(() => _answers[_currentIndex] = v),
                    ),
                ],
              ),
            ),
          ),

          // ── Navigation Buttons ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            decoration: const BoxDecoration(
              color: AppColors.bg,
              border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Row(
              children: [
                if (_currentIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentIndex--),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text(
                        '← Back',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                if (_currentIndex > 0) const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: _isLast ? 'Submit Survey ✓' : 'Continue →',
                    onTap: _nextOrSubmit,
                    isLoading: _submitting,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── MCQ Input ────────────────────────────────────────────────────────────────
class _McqInput extends StatelessWidget {
  final List<String> options;
  final int? selected;
  final ValueChanged<int> onSelect;

  const _McqInput({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(options.length, (i) {
        final isSelected = selected == i;
        return GestureDetector(
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFDE8EC) : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.accent : AppColors.border,
                width: isSelected ? 1.5 : 0.5,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.accent : AppColors.border,
                      width: 2,
                    ),
                    color: isSelected ? AppColors.accent : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    options[i],
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected ? AppColors.accent : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// ─── Text Input ───────────────────────────────────────────────────────────────
class _TextInput extends StatefulWidget {
  final String? initial;
  final ValueChanged<String> onChanged;
  const _TextInput({this.initial, required this.onChanged});

  @override
  State<_TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<_TextInput> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      maxLines: 5,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: 'Type your answer here...',
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.all(14),
      ),
    );
  }
}

// ─── Rating Input ─────────────────────────────────────────────────────────────
class _RatingInput extends StatelessWidget {
  final int? selected;
  final ValueChanged<int> onSelect;
  const _RatingInput({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (i) {
            final val = i + 1;
            final isSelected = selected == val;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 4 ? 8 : 0),
                child: GestureDetector(
                  onTap: () => onSelect(val),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 52,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accent : AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.accent : AppColors.border,
                        width: isSelected ? 1.5 : 0.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$val',
                        style: GoogleFonts.syne(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Not at all', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            Text('Extremely', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ],
    );
  }
}

// ─── Success Screen ───────────────────────────────────────────────────────────
class _SuccessScreen extends StatelessWidget {
  final Task task;
  const _SuccessScreen({required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 20),
              Text(
                'Survey Complete!',
                style: GoogleFonts.syne(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your responses have been submitted\nand validated successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '+₹${task.rewardAmount.toStringAsFixed(0)} credited',
                style: GoogleFonts.syne(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mint,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Reward will be reflected in your\nwallet within 24 hours',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Back to Home',
                color: AppColors.brand,
                onTap: () => Navigator.of(context)
                    .popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
