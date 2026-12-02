import 'package:flutter/foundation.dart';
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';
import 'notification_data.dart';
import 'notification_service.dart';

class NotificationController extends ChangeNotifier{
  NotificationController._(){

  ProfileStorage.profileVersion.addListener(() {
      _notifications = [];
      _unreadCount = 0;
      notifyListeners();
      refreshUnreadCount();
    });
  }

  static final NotificationController instance = NotificationController._();

  List<NotificationData> _notifications = [];
  NotificationCategory? _selectedCategory;
  int _unreadCount = 0;
  bool _isLoading = false;
  bool _isMarkingAll = false;
  String? _errorMessage;

  List<NotificationData> get notifications => List.unmodifiable(_notifications);
  NotificationCategory? get selectedCategory => _selectedCategory;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get isMarkingAll => _isMarkingAll;
  String? get errorMessage => _errorMessage;
  bool get hasUnread => _unreadCount > 0 || _notifications.any((n) => !n.isRead);

  Future<void> refreshUnreadCount() async {
    try {
      _unreadCount = await NotificationService.fetchUnreadCount();
      notifyListeners();
    } catch(_){
      //silent biar ga ganggu page lain
    }
  }

  Future<void> loadNotifications({
    NotificationCategory? category,
    bool updateCategory = false,
  }) async {
    if (updateCategory){
      _selectedCategory = category;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try{
      final results = await Future.wait([
        NotificationService.fetchNotifications(
          category: _selectedCategory,
          limit: 20,
        ),
        NotificationService.fetchUnreadCount(),
      ]);

      _notifications = results[0] as List<NotificationData>;
      _unreadCount = results[1] as int;
    } catch(e) {
      _errorMessage = 'Tidak dapat terhubung ke server. Periksa koneksi internetmu.';
      } finally{
        _isLoading = false;
        notifyListeners();
      }
    }

    Future<void> markAsRead(String id) async{
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index == -1 || _notifications[index].isRead) return;

      //biar UI terasa instan
      final previous = _notifications[index];
      _notifications[index] = previous.copyWith(isRead: true);
      if(_unreadCount > 0) _unreadCount--;
      notifyListeners();

      try{
        await NotificationService.markAsRead(id);
      } catch (_) {
        //rollback jika gagal
        _notifications[index] = previous;
        _unreadCount++;
        notifyListeners();
      }
    }

    Future<bool> markAllAsRead() async{
      if(!hasUnread || _isMarkingAll) return false;

      _isMarkingAll = true;
      final backupList = List<NotificationData>.from(_notifications);
      final backupUnread = _unreadCount;

      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();

      try {
      await NotificationService.markAllAsRead();
      return true;
    } catch (_) {
      _notifications = backupList;
      _unreadCount = backupUnread;
      return false;
    } finally {
      _isMarkingAll = false;
      notifyListeners();
    }
  }
}
    
  