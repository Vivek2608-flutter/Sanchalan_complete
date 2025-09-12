import 'package:flutter/material.dart';

class AppTextStyles {

  static TextStyle titleMedium(BuildContext context, {Color? color}) =>
      Theme.of(context).textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.bold,
        color: color ?? Colors.black,
      );

  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold);

  static TextStyle subtitle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold);

  static TextStyle label(BuildContext context, {Color? color}) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        fontWeight: FontWeight.bold,
        color: color ?? Colors.blueGrey,
      );

  static TextStyle value(BuildContext context, {Color? color}) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontWeight: FontWeight.w500,
        color: color ?? Colors.black54,
      );

  static TextStyle chipText(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      );

  static TextStyle hint(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        color: Colors.blueGrey.shade600,
      );


}
