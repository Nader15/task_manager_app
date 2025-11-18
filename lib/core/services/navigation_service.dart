/// Navigation service for MVVM pattern
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  
  NavigationService._internal();
  
  factory NavigationService() => _instance;

  // Add navigation methods here
  void navigateTo(String route) {
    // Implementation depends on your navigation solution
  }
  
  void goBack() {
    // Implementation depends on your navigation solution
  }
}
