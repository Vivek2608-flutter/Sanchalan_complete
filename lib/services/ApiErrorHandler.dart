import 'package:flutter/material.dart';

// Show Snackbar with the error message
void _showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

// Global API Error Handler
void handleApiError(BuildContext context, dynamic error) {
  String errorMessage = "An error occurred"; // Default error message

  try {
    // Check if the error is an API response with a 'message' field
    if (error is Map<String, dynamic> && error['message'] != null) {
      errorMessage = error['message'];
    }
    // If it's an unexpected error, display the error message
    else if (error is Exception) {
      errorMessage = error.toString();
    }
    // Fallback: If it's not an expected format, show a generic error message
    else {
      errorMessage = "An unexpected error occurred.";
    }
  } catch (e) {
    // If there's an issue extracting the message, show a fallback error message
    errorMessage = "An unexpected error occurred.";
  }

  // Display the error message in a Snackbar
  _showSnackBar(context, errorMessage);
}
