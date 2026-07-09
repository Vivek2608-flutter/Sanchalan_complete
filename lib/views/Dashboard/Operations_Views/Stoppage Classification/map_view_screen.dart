import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qtloads_sanchalan/Utils/CommonAppBar.dart';
import 'dart:ui';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../view_models/Dashboard/Opeartions_ViewModel/Stoppage Classification/webview_viewmodel.dart';
import '../../../../utils/size_config.dart';

class WebViewPage extends StatelessWidget {
  const WebViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return ChangeNotifierProvider(
      create: (_) => WebViewViewModel(),
      child: const _WebViewScreen(),
    );
  }
}

// class _WebViewScreen extends StatelessWidget {
//   const _WebViewScreen();
//
//   @override
//   Widget build(BuildContext context) {
//     final viewModel = Provider.of<WebViewViewModel>(context);
//
//     return PopScope(
//       canPop: true, // Allow back navigation
//       onPopInvokedWithResult: (didPop, result) async {
//         if (didPop) return;
//
//         final canGoBack = await viewModel.controller.canGoBack();
//         if (canGoBack) {
//           viewModel.controller.goBack();
//         } else {
//           Navigator.pop(context);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           title: Text(
//             "Stoppage Classification",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: SizeConfig.adaptiveFontSize(20.0),
//             ),
//           ),
//           backgroundColor: const Color(0xFF00559D),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
//             onPressed: () async {
//               if (await viewModel.goBack()) {
//                 Navigator.pop(context);
//               }
//             },
//           ),
//         ),
//         body: SafeArea(
//           child: Stack(
//             children: [
//               RefreshIndicator(
//                 onRefresh: () async {
//                   viewModel.setError(false);
//                   viewModel.controller.reload();
//                 },
//                 child: viewModel.hasError
//                     ? _buildErrorPage(viewModel)
//                     : WebViewWidget(controller: viewModel.controller),
//               ),
//               if (viewModel.isLoading)
//                 Container(
//                   color: Colors.black.withOpacity(0.3),
//                   child: Center(
//                     child: BackdropFilter(
//                       filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
//                       child: const CircularProgressIndicator(),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildErrorPage(WebViewViewModel viewModel) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 30),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red, size: 80),
//             const SizedBox(height: 20),
//             Text(
//               "Oops! Something went wrong.",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: SizeConfig.adaptiveFontSize(18.0),
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               "The page could not be loaded. Please check your internet connection or try again later.",
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14.0)),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 viewModel.setError(false);
//                 viewModel.controller.reload();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF00559D),
//               ),
//               child: const Text("Retry",style: TextStyle(color: Colors.white)),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

class _WebViewScreen extends StatelessWidget {
  const _WebViewScreen();

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<WebViewViewModel>(context);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldPop = await viewModel.goBack();
        if (shouldPop) Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CommonAppBar(
          title: "Stoppage Classification",
        ),
        // appBar: AppBar(
        //   title: Text(
        //     "Stoppage Classification",
        //     style: TextStyle(
        //       color: Colors.white,
        //       fontSize: SizeConfig.adaptiveFontSize(20.0),
        //     ),
        //   ),
        //   backgroundColor: const Color(0xFF00559D),
        //   leading: IconButton(
        //     icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        //     onPressed: () async {
        //       if (await viewModel.goBack()) {
        //         Navigator.pop(context);
        //       }
        //     },
        //   ),
        // ),
        body: SafeArea(
          child: Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  viewModel.setError(false);
                  await viewModel.fetchUrl(); // use updated logic with permission
                },
                child: viewModel.hasError
                    ? _buildErrorPage(viewModel)
                    : WebViewWidget(controller: viewModel.controller),
              ),
              if (viewModel.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
                      child: const CircularProgressIndicator(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorPage(WebViewViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 80),
            const SizedBox(height: 20),
            Text(
              "Oops! Something went wrong.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.adaptiveFontSize(18.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "The page could not be loaded. Please check your internet connection or try again later.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: SizeConfig.adaptiveFontSize(14.0)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                viewModel.setError(false);
                await viewModel.fetchUrl(); // call full reload (with permissions)
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00559D),
              ),
              child: const Text("Retry", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}

