import 'package:flutter/material.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

Future<void> showModernDialog(
    BuildContext context, {
      required String title,
      required String message,

      int? attemptsLeft,
      String? supportEmail,

      IconData icon = Icons.info_outline,
      Color iconColor = Colors.blue,
      Duration duration = const Duration(seconds: 5),
    }) async {

    // Build full message dynamically
    // String fullMessage = message;
    //
    // if (supportEmail != null) {
    //   fullMessage += "\nSupport: $supportEmail";
    // }
    //
    // if (attemptsLeft != null) {
    //   fullMessage += "\nAttempts left: $attemptsLeft";
    // }


  showDialog(
    context: context,
    // barrierDismissible: false,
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
            // Text(
            //   message,
            //   textAlign: TextAlign.center,
            //   style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.grey[700]),
            // ),
            // Text(
            //   fullMessage,
            //   textAlign: TextAlign.center,
            //   style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.grey[700]),
            // ),
            /// 🔹 Rich message
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14), color: Colors.grey[700]),
                children: [
                  TextSpan(text: message),

                  if (supportEmail != null) ...[
                    const TextSpan(text: '\n\n'),
                    const TextSpan(
                      // text: 'Support: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: supportEmail,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        fontSize: SizeConfig.adaptiveFontSize(16)
                      ),
                    ),
                  ],

                  if (attemptsLeft != null) ...[
                    const TextSpan(text: '\n\n'),
                    const TextSpan(
                      text: 'Attempts left: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: attemptsLeft.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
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


Future<void> showModernActionDialog(
    BuildContext context, {
      required String title,
      required String message,

      IconData icon = Icons.info_outline_rounded,
      Color iconColor = Colors.blue,

      String buttonText = 'OK',
      VoidCallback? onPressed,

      bool barrierDismissible = false,
    }) async {
  showDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: SizeConfig.adaptivePadding(24),
      child: Container(
        padding: SizeConfig.adaptivePadding(24),
        decoration: BoxDecoration(
          color: Theme.of(context).dialogBackgroundColor,
          borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(22)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔵 Icon bubble
            Container(
              padding: SizeConfig.adaptivePadding(16),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: SizeConfig.adaptiveIconSize(38),
                color: iconColor,
              ),
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(20)),

            // 🏷 Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(18),
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(12)),

            // 📝 Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(14),
                color: Colors.grey[700],
              ),
            ),

            SizedBox(height: SizeConfig.adaptiveHeight(24)),

            // 🔘 Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: iconColor,
                  foregroundColor: Colors.white,
                  padding: SizeConfig.adaptivePadding(14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SizeConfig.adaptiveRadius(14),
                    ),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  onPressed?.call();
                },
                child: Text(
                  buttonText,
                  style: TextStyle(
                    fontSize: SizeConfig.adaptiveFontSize(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
