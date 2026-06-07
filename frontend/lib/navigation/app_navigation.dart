import 'package:flutter/material.dart';

void popToMain(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

PreferredSizeWidget learnyAppBar(
  BuildContext context, {
  String? title,
}) {
  return AppBar(
    leading: BackButton(onPressed: () => popToMain(context)),
    title: title == null ? null : Text(title),
  );
}

class LearnyPopToMainScope extends StatelessWidget {
  const LearnyPopToMainScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          popToMain(context);
        }
      },
      child: child,
    );
  }
}
