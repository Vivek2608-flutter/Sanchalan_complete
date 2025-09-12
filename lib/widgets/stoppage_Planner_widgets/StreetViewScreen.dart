import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class StreetViewScreen extends StatelessWidget {
  final double latitude;
  final double longitude;

  const StreetViewScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    final html = """
    <!DOCTYPE html>
    <html>
      <head>
        <meta name="viewport" content="initial-scale=1.0">
        <style>html,body,#street-view { height:100%; margin:0; padding:0; }</style>
        <script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyBEdd8Qpo5NgpeDCzPUYtNkLzwprPyUEoQ"></script>
        <script>
          function init() {
            const panorama = new google.maps.StreetViewPanorama(
              document.getElementById('street-view'),
              { position: {lat: $latitude, lng: $longitude}, pov: {heading: 165, pitch: 0}, zoom: 1 }
            );
          }
          window.onload = init;
        </script>
      </head>
      <body>
        <div id="street-view"></div>
      </body>
    </html>
    """;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF00559D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios, // iPhone-style back icon
            color: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Street View",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true, // optional: center the title like iOS
      ),
      body: WebViewWidget(
        controller: WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadHtmlString(html),
      ),
    );
  }
}
