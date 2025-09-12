import 'package:flutter/widgets.dart';

class SizeConfig {
  static late double screenWidth;
  static late double screenHeight;
  static late double textScaleFactor;
  static late double devicePixelRatio;
  static late bool isPortrait;

  static void init(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
    textScaleFactor = mediaQuery.textScaleFactor; // Adjusts to user’s font settings
    devicePixelRatio = mediaQuery.devicePixelRatio; // Considers high-resolution displays
    isPortrait = mediaQuery.orientation == Orientation.portrait;
  }

  // Scaled width (based on reference width)
  static double width(double inputWidth, {double referenceWidth = 375.0}) {
    return (inputWidth / referenceWidth) * screenWidth;
  }

  // Scaled height (based on reference height)
  static double height(double inputHeight, {double referenceHeight = 812.0}) {
    return (inputHeight / referenceHeight) * screenHeight;
  }

  // Scaled font size (text scaling included)
  static double fontSize(double inputSize) {
    return inputSize * textScaleFactor;
  }
  static double text(double fontSize) {
    return fontSize * textScaleFactor; // Scales text with phone display size settings
  }

  // Responsive padding based on screen width
  static double padding(double inputPadding) {
    return width(inputPadding);
  }

  // Responsive margin based on screen width
  static double margin(double inputMargin) {
    return width(inputMargin);
  }

  // Responsive radius for rounded corners
  static double radius(double inputRadius) {
    return width(inputRadius);
  }
  // Responsive icon size
  static double iconSize(double inputSize, {double referenceWidth = 375.0}) {
    return (inputSize / referenceWidth) * screenWidth;
  }

  // Adaptive sizing based on device type
  static double adaptiveSize(double size, {double small = 320.0, double medium = 375.0, double large = 414.0}) {
    if (screenWidth <= small) {
      return size * 0.8; // Smaller screens
    } else if (screenWidth <= medium) {
      return size; // Medium screens
    } else if (screenWidth <= large) {
      return size * 1.1; // Larger screens
    } else {
      return size * 1.2; // Extra large screens
    }
  }

  // Adaptive font size with clamping to avoid extremes
  static double adaptiveFontSize(double baseSize, {double minSize = 12, double maxSize = 24}) {
    double scaledSize = baseSize * textScaleFactor;
    return scaledSize.clamp(minSize, maxSize);
  }

  // Adaptive width based on screen width
  static double adaptiveWidth(double baseWidth) {
    return screenWidth * (baseWidth / 375.0); // 375 is the base design width (like iPhone X)
  }

  // Adaptive height based on screen height
  static double adaptiveHeight(double baseHeight) {
    return screenHeight * (baseHeight / 812.0); // 812 is the base design height (like iPhone X)
  }

  // Adaptive radius for rounded elements
  static double adaptiveRadius(double baseRadius) {
    return adaptiveWidth(baseRadius); // Use width scaling for consistency
  }

  // Adaptive icon size
  static double adaptiveIconSize(double baseSize) {
    return adaptiveWidth(baseSize);
  }

  // Adaptive padding
  static EdgeInsets adaptivePadding(double basePadding, {bool symmetric = false}) {
    double scaledPadding = adaptiveWidth(basePadding);

    return symmetric
        ? EdgeInsets.symmetric(horizontal: scaledPadding, vertical: scaledPadding)
        : EdgeInsets.all(scaledPadding);
  }


  // Determine responsive column count based on screen width
  static int responsiveColumnCount({int baseCount = 2}) {
    if (screenWidth >= 1200) {
      return 4;
    } else if (screenWidth >= 800) {
      return 3;
    } else {
      return baseCount;
    }
  }

}
