
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/reminder_service.dart';
import 'auth_repository.dart';

class RemindingAuthRepository implements AuthRepository {
  RemindingAuthRepository(this._inner);

  final AuthRepository _inner;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final user = await _inner.signIn(
      email: email,
      password: password,
      expectedRole: expectedRole,
    );

    final Future<void> task;

    if (user.role == UserRole.volunteer) {
      task = ReminderService.instance
          .scheduleDailyReminders()
          .then((_) => ReminderService.instance.checkScheduledReminders());
    } else {
      task = ReminderService.instance.cancelReminders();
    }

    unawaited(
      task.catchError((Object e) {
        debugPrint('Reminders could not be updated: $e');
      }),
    );

    return user;
  }

  @override
  Future<void> signOut() async {
    try {
      await ReminderService.instance.cancelReminders();
    } catch (e) {
      debugPrint('Reminders could not be cancelled: $e');
    }

    await _inner.signOut();
  }

  @override
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  }) {
    return _inner.changePassword(
      userId: userId,
      newPassword: newPassword,
    );
  }
}
