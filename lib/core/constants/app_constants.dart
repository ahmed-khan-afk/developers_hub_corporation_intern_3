class AppConstants {
  static const String tasksKey = 'taskflow_tasks';
  static const String themeKey = 'taskflow_theme';

  static const Duration shortAnim = Duration(milliseconds: 200);
  static const Duration mediumAnim = Duration(milliseconds: 400);
  static const Duration longAnim = Duration(milliseconds: 600);

  static const List<String> priorities = ['Low', 'Medium', 'High', 'Critical'];

  static const List<String> categories = [
    'Personal', 'Work', 'Shopping', 'Health', 'Finance', 'Study', 'Other',
  ];

  static const Map<String, String> categoryEmojis = {
    'Personal': '🧘', 'Work': '💼', 'Shopping': '🛒',
    'Health': '❤️', 'Finance': '💰', 'Study': '📚', 'Other': '✨',
  };
}
