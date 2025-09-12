import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:qtloads_sanchalan/views/software_update_page.dart';

import 'inAppUpdateScreen.dart';


class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(LucideIcons.refreshCw, color: Colors.blueAccent),
            title: Text("Software Update"),
            subtitle: Text("Check for the latest system updates"),
            trailing: Icon(Icons.arrow_forward_ios, size: 18),
            onTap: () {
              Navigator.push(
                context,
                // MaterialPageRoute(builder: (context) => SoftwareUpdatePage()),
                MaterialPageRoute(builder: (context) => InAppUpdateScreen()),

              );
            },
          ),
          Divider(),
          // ListTile(
          //   leading: Icon(LucideIcons.info, color: Colors.grey),
          //   title: Text("App Version"),
          //   subtitle: Text("1.0.0"), // Fetch dynamically if needed
          // ),
        ],
      ),
    );
  }
}
