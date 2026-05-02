import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension StringExtensions on String {
  String get capitalizeFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String truncate(int maxLength, {String ellipsis = '…'}) =>
      length <= maxLength ? this : '${substring(0, maxLength)}$ellipsis';

  bool get isValidUrl =>
      startsWith('http://') || startsWith('https://');
}

extension DoubleExtensions on double {
  String toProgressPercent() => '${(this * 100).toStringAsFixed(0)}%';

  String formatFileSize() {
    if (this < 1024) return '${toStringAsFixed(0)} B';
    if (this < 1048576) return '${(this / 1024).toStringAsFixed(1)} Ko';
    return '${(this / 1048576).toStringAsFixed(1)} Mo';
  }
}

extension IntExtensions on int {
  String toFormattedNumber() => NumberFormat.compact().format(this);

  String toDuration() {
    final minutes = this ~/ 60;
    final seconds = this % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

extension ContextExtensions on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isMobile => screenWidth < 600;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[700] : const Color(0xFF6C63FF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

extension ListExtensions<T> on List<T> {
  List<T> safeSublist(int start, int end) {
    if (start >= length) return [];
    return sublist(start, end.clamp(0, length));
  }
}
