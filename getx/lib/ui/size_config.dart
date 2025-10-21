import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SizeConfig {
  // Private constructor
  SizeConfig._();

  // Get the screen size using MediaQuery
  static double get screenWidth {
    final context = _getContext();
    if (context != null) {
      return MediaQuery.of(context).size.width;
    }
    // Default value if context is not available
    return 392.7; // Common width for mobile devices
  }

  static double get screenHeight {
    final context = _getContext();
    if (context != null) {
      return MediaQuery.of(context).size.height;
    }
    // Default value if context is not available
    return 781.1; // Common height for mobile devices
  }

  static Orientation get orientation {
    final context = _getContext();
    if (context != null) {
      return MediaQuery.of(context).orientation;
    }
    return Orientation.portrait;
  }

  // Helper method to get the BuildContext
  static BuildContext? _getContext() {
    try {
      return Get.context;
    } catch (e) {
      debugPrint('Error getting context: $e');
      return null;
    }
  }
  
  // Helper methods for responsive design
  static double get blockSizeHorizontal => screenWidth / 100;
  static double get blockSizeVertical => screenHeight / 100;
  
  // Get the proportionate height as per screen size
  static double getProportionateScreenHeight(double inputHeight) {
    // 812 is the layout height that designer use
    return (inputHeight / 812.0) * screenHeight;
  }
  
  // Get the proportionate width as per screen size
  static double getProportionateScreenWidth(double inputWidth) {
    // 375 is the layout width that designer use
    return (inputWidth / 375.0) * screenWidth;
  }
}

// Get the proportionate height as per screen size
double getProportionateScreenHeight(double inputHeight) {
  double screenHeight = SizeConfig.screenHeight;
  // 812 is the layout height that designer use
  return (inputHeight / 812.0) * screenHeight;
}

// Get the proportionate height as per screen size
double getProportionateScreenWidth(double inputWidth) {
  double screenWidth = SizeConfig.screenWidth;
  // 375 is the layout width that designer use
  return (inputWidth / 375.0) * screenWidth;
}
