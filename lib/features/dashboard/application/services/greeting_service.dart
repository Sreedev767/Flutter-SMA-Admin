class GreetingService {
  const GreetingService();

  String getGreetingPrefix(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  String getGreetingWithUser(DateTime dateTime, String fullName) {
    final prefix = getGreetingPrefix(dateTime);
    final firstName = fullName.trim().split(' ').first;
    if (firstName.isEmpty) return prefix;
    return '$prefix, $firstName';
  }
}
