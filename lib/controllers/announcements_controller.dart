
import 'package:flutter/foundation.dart';

import '../data/services.dart';
import '../models/announcement.dart';

class AnnouncementsController extends ChangeNotifier {
  AnnouncementsController(this.userId);

  final String userId;

  List<Announcement> _items = [];
  Set<String> _newThisVisit = {};
  bool _loading = true;
  String? _error;

  List<Announcement> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  int get unreadCount => _items.where((a) => !a.isRead).length;

  bool isNewThisVisit(String id) => _newThisVisit.contains(id);

  Future<void> load({bool quiet = false}) async {
    if (!quiet) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _items = await announcementRepository.getAnnouncements(userId);
      _error = null;
    } catch (e, stackTrace) {
      debugPrint('ANNOUNCEMENT ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!quiet || _items.isEmpty) {
        _error = "Couldn't load announcements.";
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> openInbox() async {
    final unread = _items
        .where((a) => !a.isRead)
        .map((a) => a.id)
        .toSet();

    if (unread.isEmpty) return;

    _newThisVisit = {..._newThisVisit, ...unread};

    _items = [
      for (final a in _items) a.copyWith(isRead: true),
    ];

    notifyListeners();

    try {
      await announcementRepository.markAllRead(userId);
    } catch (e) {
      debugPrint('MARK ANNOUNCEMENTS READ ERROR: $e');
    }
  }

  void leaveInbox() {
    if (_newThisVisit.isEmpty) return;

    _newThisVisit = {};
    notifyListeners();
  }
}
