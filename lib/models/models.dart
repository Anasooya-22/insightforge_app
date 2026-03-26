// ─── Respondent ───────────────────────────────────────────────────────────────
class Respondent {
  final String id;
  final String name;
  final String phoneNumber;
  final int age;
  final String gender;
  final String location;
  final String deviceType;
  final double qualityScore;

  const Respondent({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.age,
    required this.gender,
    required this.location,
    required this.deviceType,
    required this.qualityScore,
  });

  factory Respondent.fromJson(Map<String, dynamic> json) => Respondent(
        id: json['respondent_id'] ?? '',
        name: json['name'] ?? '',
        phoneNumber: json['phone_number'] ?? '',
        age: json['age'] ?? 0,
        gender: json['gender'] ?? '',
        location: json['location'] ?? '',
        deviceType: json['device_type'] ?? 'App',
        qualityScore: (json['quality_score'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'respondent_id': id,
        'name': name,
        'phone_number': phoneNumber,
        'age': age,
        'gender': gender,
        'location': location,
        'device_type': deviceType,
        'quality_score': qualityScore,
      };

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}

// ─── Task ─────────────────────────────────────────────────────────────────────
enum TaskType { survey, photo, audio }
enum TaskStatus { assigned, inProgress, completed, expired }

class Task {
  final String id;
  final String studyId;
  final TaskType taskType;
  final String channel;
  final TaskStatus status;
  final String title;
  final String description;
  final double rewardAmount;
  final int estimatedMinutes;
  final int totalQuestions;
  final int completedQuestions;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.studyId,
    required this.taskType,
    required this.channel,
    required this.status,
    required this.title,
    required this.description,
    required this.rewardAmount,
    required this.estimatedMinutes,
    required this.totalQuestions,
    required this.completedQuestions,
    required this.createdAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['task_id'] ?? '',
        studyId: json['study_id'] ?? '',
        taskType: _parseTaskType(json['task_type']),
        channel: json['channel'] ?? 'App',
        status: _parseStatus(json['status']),
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        rewardAmount: (json['reward_amount'] ?? 0).toDouble(),
        estimatedMinutes: json['estimated_minutes'] ?? 5,
        totalQuestions: json['total_questions'] ?? 0,
        completedQuestions: json['completed_questions'] ?? 0,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );

  static TaskType _parseTaskType(String? type) {
    switch (type?.toLowerCase()) {
      case 'photo': return TaskType.photo;
      case 'audio': return TaskType.audio;
      default: return TaskType.survey;
    }
  }

  static TaskStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'in_progress': return TaskStatus.inProgress;
      case 'completed': return TaskStatus.completed;
      case 'expired': return TaskStatus.expired;
      default: return TaskStatus.assigned;
    }
  }

  double get progressPercent =>
      totalQuestions > 0 ? completedQuestions / totalQuestions : 0;
}

// ─── Question ─────────────────────────────────────────────────────────────────
enum QuestionType { mcq, text, rating }

class Question {
  final String id;
  final String surveyId;
  final String questionText;
  final QuestionType questionType;
  final List<String> options; // for MCQ

  const Question({
    required this.id,
    required this.surveyId,
    required this.questionText,
    required this.questionType,
    this.options = const [],
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['question_id'] ?? '',
        surveyId: json['survey_id'] ?? '',
        questionText: json['question_text'] ?? '',
        questionType: _parseType(json['question_type']),
        options: List<String>.from(json['options'] ?? []),
      );

  static QuestionType _parseType(String? type) {
    switch (type?.toLowerCase()) {
      case 'text': return QuestionType.text;
      case 'rating': return QuestionType.rating;
      default: return QuestionType.mcq;
    }
  }
}

// ─── Response ─────────────────────────────────────────────────────────────────
class SurveyResponse {
  final String questionId;
  final String userId;
  final String answer;

  const SurveyResponse({
    required this.questionId,
    required this.userId,
    required this.answer,
  });

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'userId': userId,
        'answer': answer,
      };
}

// ─── Reward ───────────────────────────────────────────────────────────────────
enum RewardStatus { pending, paid }

class Reward {
  final String id;
  final String respondentId;
  final double amount;
  final RewardStatus status;
  final DateTime? creditedAt;

  const Reward({
    required this.id,
    required this.respondentId,
    required this.amount,
    required this.status,
    this.creditedAt,
  });

  factory Reward.fromJson(Map<String, dynamic> json) => Reward(
        id: json['reward_id'] ?? '',
        respondentId: json['respondent_id'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        status: json['reward_status'] == 'paid' ? RewardStatus.paid : RewardStatus.pending,
        creditedAt: json['credited_at'] != null
            ? DateTime.tryParse(json['credited_at'])
            : null,
      );
}

// ─── History Item ─────────────────────────────────────────────────────────────
class HistoryItem {
  final String taskId;
  final String title;
  final TaskStatus status;
  final double rewardAmount;
  final DateTime submittedAt;

  const HistoryItem({
    required this.taskId,
    required this.title,
    required this.status,
    required this.rewardAmount,
    required this.submittedAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        taskId: json['task_id'] ?? '',
        title: json['title'] ?? '',
        status: Task._parseStatus(json['status']),
        rewardAmount: (json['reward_amount'] ?? 0).toDouble(),
        submittedAt:
            DateTime.tryParse(json['submitted_at'] ?? '') ?? DateTime.now(),
      );
}
