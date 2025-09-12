import 'package:flutter/material.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

Future<void> showModernDialog(
    BuildContext context, {
      required String title,
      required String message,
      IconData icon = Icons.info_outline,
      Color iconColor = Colors.blue,
      Duration duration = const Duration(seconds: 5),
    }) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(16))),
      child: Padding(
        padding: SizeConfig.adaptivePadding(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: SizeConfig.adaptiveIconSize(48)),
            SizedBox(height: SizeConfig.adaptiveHeight(16)),
            Text(
              title,
              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(18), fontWeight: FontWeight.bold),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(12)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.grey[700]),
            ),
            SizedBox(height: SizeConfig.adaptiveHeight(16)),
            CircularProgressIndicator(strokeWidth: 2),
          ],
        ),
      ),
    ),
  );

  await Future.delayed(duration);

  if (context.mounted) {
    Navigator.of(context, rootNavigator: true).pop();
  }
}
