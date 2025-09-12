import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:qtloads_sanchalan/Utils/size_config.dart';

void showCustomSnackBar(
    BuildContext context,
    String message, {
      bool isError = false,
    }) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
      duration: const Duration(seconds: 5),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SizeConfig.adaptiveRadius(8)),
      ),
      margin: EdgeInsets.symmetric(horizontal: SizeConfig.adaptiveWidth(16), vertical: SizeConfig.adaptiveHeight(12)),
    ),
  );
}
