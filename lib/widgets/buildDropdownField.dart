import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../Utils/size_config.dart';

Widget buildDropdownField({
  required String label,
  required String? selectedOption,
  required Function(String?) onChanged,
  required List<String> options,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(16.0), fontWeight: FontWeight.bold),
      ),
      SizedBox(height: SizeConfig.adaptiveHeight(8.0)),
      DropdownButton<String>(
        value: selectedOption,
        onChanged: onChanged,
        items: options.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
      ),
    ],
  );
}
