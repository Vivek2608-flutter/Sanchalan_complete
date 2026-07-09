import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/network_service.dart'; // Import your NetworkService.

class GlobalScaffold extends StatelessWidget {
  final Widget child;

  const GlobalScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Your page content
          child,

          // Internet status banner at the top
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Consumer<NetworkService>(
              builder: (context, networkService, _) {
                return AnimatedOpacity(
                  opacity: networkService.showBanner ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 300),
                  child: Container(
                    color: networkService.bannerColor,
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Text(
                      networkService.bannerMessage,
                      style: TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
