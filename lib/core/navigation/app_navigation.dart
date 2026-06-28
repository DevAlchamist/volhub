import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/router.dart';
import 'package:volhub/core/constants/app_routes.dart';

/// Opens a full-screen route on the root navigator (above the tab shell).
extension AppNavigation on BuildContext {
  void pushOverlay(String location) {
    final rootContext = rootNavigatorKey.currentContext;
    if (rootContext != null) {
      GoRouter.of(rootContext).push(location);
      return;
    }
    push(location);
  }

  void pushEventDetails(String eventId) {
    pushOverlay(AppRoutes.eventDetailsPath(eventId));
  }

  void pushEventApply(String eventId) {
    pushOverlay('/events/$eventId/apply');
  }

  void pushEventRegister(String eventId) {
    pushOverlay('/events/$eventId/register');
  }
}
