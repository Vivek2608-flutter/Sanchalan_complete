import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/network_service.dart';

class InternetStatusBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final networkService = Provider.of<NetworkService>(context);

    return AnimatedSlide(
      duration: Duration(milliseconds: 300),
      offset: networkService.showBanner ? Offset(0, 0) : Offset(0, -1),
      child: Container(
        width: double.infinity,
        color: networkService.bannerColor,
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            networkService.bannerMessage,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
