import 'package:flutter/material.dart';

/// A soft cross-fade between screens, instead of the default slide.
Route<T> fadeRoute<T>(
    Widget page, {
      Duration duration = const Duration(milliseconds: 500),
    }) {
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    ),
  );
}