import 'package:flutter/material.dart';

/// Timeline blue — RGB(21, 101, 192). Matches the lesson line color.
const int kTimelineBlueR = 21;
const int kTimelineBlueG = 101;
const int kTimelineBlueB = 192;

const Color kTimelineBlue = Color.fromRGBO(
  kTimelineBlueR,
  kTimelineBlueG,
  kTimelineBlueB,
  1,
);

/// Timeline red for sector 2.
const Color kTimelineRed = Color.fromRGBO(223, 47, 47, 1);

Color timelineColorForSector(int sector) {
  return sector == 2 ? kTimelineBlue: kTimelineBlue;
}

/// Top app bar background tint. Lower alpha = lighter header; raise toward 1 for
/// a stronger blue.
const double kTopHeaderBackgroundAlpha = 0.5;

const Color kTopHeaderBackground = Color.fromRGBO(
  kTimelineBlueR,
  kTimelineBlueG,
  kTimelineBlueB,
  kTopHeaderBackgroundAlpha,
);

/// Matches lesson header text on the timeline.
const Color kHeaderTextColor = Color(0xFF1D1B20);

/// Light blue highlight behind the active bottom-nav tab.
const Color kNavBarActiveBackground = Color(0xFFE3F2FD);

/// App bar title size — change this to tweak header font size.
const double kAppBarTitleFontSize = 18;

/// Letter spacing for the lessons tab sector title (e.g. "SECTOR 1").
const double kSectorTitleLetterSpacing = 1.2;

/// Horizontal padding inside the lessons tab app bar title row.
const double kLessonAppBarHorizontalPadding = 35;

const double kActionButtonHeight = 56;
const double kActionButtonFontSize = 18;
const double kActionButtonBorderRadius = 20;

ButtonStyle learnyActionButtonStyle() {
  return FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(kActionButtonHeight),
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kActionButtonBorderRadius),
    ),
    textStyle: const TextStyle(
      fontSize: kActionButtonFontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
    ),
  );
}
