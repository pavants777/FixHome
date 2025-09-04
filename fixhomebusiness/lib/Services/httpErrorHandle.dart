import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Show custom error dialog
void showErrorDialog(BuildContext context, String message, VoidCallback onFail) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onFail(); 
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  });
}

void httpErrorHandle({
  required http.Response response,
  required BuildContext context,
  required VoidCallback onSuccess,
  required VoidCallback onFail,
}) {
  switch (response.statusCode) {
    case 200:
      onSuccess();
      break;

    case 400:
      final msg = jsonDecode(response.body)['error'] ?? 'Unknown error';
      showErrorDialog(context, msg, onFail);
      break;

    case 500:
      final error = jsonDecode(response.body)['error'] ?? 'Unknown error';
      showErrorDialog(context, error, onFail);
      break;

    default:
      showErrorDialog(context, response.body, onFail);
  }
}
