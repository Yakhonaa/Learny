import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Black status bar + nav bar with light system icons (time, signal, battery).
const SystemUiOverlayStyle kSystemUiOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.black,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.black,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarDividerColor: Colors.black,
);

void applySystemUiOverlay() {
  SystemChrome.setSystemUIOverlayStyle(kSystemUiOverlay);
}
