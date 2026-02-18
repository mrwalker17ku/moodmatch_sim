import 'package:flutter/material.dart';

// Helper to navigate from nested screens
void navigateToFavorites(BuildContext context) {
  // Find the HomeScreen state in the widget tree
  final modalRoute = ModalRoute.of(context);
  if (modalRoute != null) {
    // Pop to root then navigate to favorites
    Navigator.popUntil(context, (route) => route.isFirst);
    // You'll need to adjust this based on your navigation structure
  }
}

// Alternative: Use a global navigator key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Or use a state management solution like Provider