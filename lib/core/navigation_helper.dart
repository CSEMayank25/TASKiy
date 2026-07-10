import 'package:flutter/material.dart';

// 🔄 Renamed to GlobalNavExt to avoid any overlap
extension GlobalNavExt on BuildContext {
  void pushInventory(Widget page) {
    Navigator.pushAndRemoveUntil(
      this,
      MaterialPageRoute(builder: (_) => page),
          (route) => false,
    );
  }
}