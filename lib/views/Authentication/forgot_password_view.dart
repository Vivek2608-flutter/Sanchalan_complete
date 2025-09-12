import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/Authentication/forgot_password_viewmodel.dart';


class ForgotPasswordView extends StatefulWidget {
  @override
  _ForgotPasswordViewState createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final TextEditingController idController = TextEditingController();

  void showSnackBar(BuildContext context, String message, {bool isError = true}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars(); // Clear existing SnackBars
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ForgotPasswordViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: idController,
              decoration: InputDecoration(
                labelText: 'Enter ID',
                prefixIcon: Icon(Icons.person),
              ),
              keyboardType: TextInputType.text,
            ),
            SizedBox(height: 20),
            if (viewModel.isLoading)
              CircularProgressIndicator()
            else
              ElevatedButton(
                onPressed: () async {
                  final id = idController.text.trim();

                  if (id.isEmpty) {
                    showSnackBar(context, 'ID cannot be empty');
                    return;
                  }

                  final success = await viewModel.resetPassword(id);

                  if (success) {
                    showSnackBar(context, 'Password reset link sent', isError: false);
                    Navigator.pop(context);
                  } else {
                    showSnackBar(context, 'Invalid ID');
                  }
                },
                child: Text('Reset Password'),
              ),
          ],
        ),
      ),
    );
  }
}
