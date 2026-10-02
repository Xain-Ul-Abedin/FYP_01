import 'package:flutter/material.dart';

final GlobalKey<ScaffoldState> rootScaffoldKey = GlobalKey<ScaffoldState>();

void openRootDrawer() {
  if (rootScaffoldKey.currentState != null) {
    rootScaffoldKey.currentState!.openDrawer();
  }
}

void closeRootDrawer() {
  if (rootScaffoldKey.currentState != null &&
      rootScaffoldKey.currentState!.isDrawerOpen) {
    rootScaffoldKey.currentState!.closeDrawer();
  }
}
