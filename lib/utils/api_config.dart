class ApiConfig {
  // Change this to your backend URL
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';

  // Respondent
  static const String profile = '$baseUrl/respondent/profile';
  static const String updateProfile = '$baseUrl/respondent/profile';

  // Tasks
  static const String tasks = '$baseUrl/tasks';
  static String taskById(String id) => '$baseUrl/tasks/$id';

  // Surveys & Questions
  static String studyFull(String studyId) => '$baseUrl/studies/$studyId/full';
  static String questions(String studyId) => '$baseUrl/questions/$studyId';

  // Responses
  static const String submitResponse = '$baseUrl/responses';

  // Rewards
  static const String rewards = '$baseUrl/rewards';
  static const String withdrawReward = '$baseUrl/rewards/withdraw';

  // History
  static const String history = '$baseUrl/respondent/history';
}
