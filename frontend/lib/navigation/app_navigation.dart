import 'package:flutter/material.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/theme/system_ui_style.dart';

void popToMain(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

PreferredSizeWidget learnyAppBar(
  BuildContext context, {
  String? title,
  String? subtitle,
  Widget? titleWidget,
  VoidCallback? onBack,
  bool showBackButton = true,
  bool centerTitle = true,
  double titleHorizontalPadding = 0,
}) {
  final resolvedTitle = titleWidget ??
      (title == null
          ? null
          : subtitle == null
              ? Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kHeaderTextColor,
                        fontSize: kAppBarTitleFontSize,
                      ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kHeaderTextColor,
                            fontSize: kAppBarTitleFontSize,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: kHeaderTextColor.withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ));

  return AppBar(
    automaticallyImplyLeading: showBackButton,
    centerTitle: centerTitle,
    titleSpacing: titleHorizontalPadding > 0 ? 0 : null,
    leading: showBackButton
        ? BackButton(onPressed: onBack ?? () => popToMain(context))
        : null,
    title: resolvedTitle == null
        ? null
        : titleHorizontalPadding > 0
            ? Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: titleHorizontalPadding,
                ),
                child: resolvedTitle,
              )
            : resolvedTitle,
    backgroundColor: kTopHeaderBackground,
    foregroundColor: kHeaderTextColor,
    iconTheme: const IconThemeData(color: kHeaderTextColor),
    systemOverlayStyle: kSystemUiOverlay,
    elevation: 0,
    scrolledUnderElevation: 0,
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
