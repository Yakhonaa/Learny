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

/// App bar title size — change this to tweak header font size.
const double kAppBarTitleFontSize = 18;

/// Horizontal padding inside the lessons tab app bar title row.
const double kLessonAppBarHorizontalPadding = 35;

/// App bar completion ring — brighter than lesson bubble rings.
const Color kAppBarProgressRingTrack = Color(0xFFF5F5F5);
const Color kAppBarProgressRingProgress = Color(0xFF00E676);
