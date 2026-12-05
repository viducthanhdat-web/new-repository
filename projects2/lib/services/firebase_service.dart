import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Hàm xử lý thông báo đẩy khi ứng dụng đang chạy ngầm hoặc đã tắt (Background / Terminated)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM Background Message nhận được: ${message.messageId} - ${message.notification?.title}');
}

class AppFirebaseService {
  AppFirebaseService._internal();
  static final AppFirebaseService instance = AppFirebaseService._internal();

  // 1. Firebase Analytics
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  // 2. Firebase Storage
  final FirebaseStorage storage = FirebaseStorage.instance;

  // 3. Firebase Remote Config
  final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

  // 4. Firebase Cloud Messaging (FCM)
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Trạng thái quyền thông báo & FCM Token của Client
  AuthorizationStatus notificationStatus = AuthorizationStatus.notDetermined;
  String? fcmToken;

  // Luồng phát thông báo đẩy nhận được về Client khi đang mở app (Foreground)
  final StreamController<RemoteMessage> _messageController =
      StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get onMessageStream => _messageController.stream;

  final List<RemoteMessage> receivedMessages = [];

  /// Khởi tạo và thiết lập toàn bộ các dịch vụ Firebase
  Future<void> initServices() async {
    // --- 1. Khởi tạo Crashlytics (Mobile/Desktop) ---
    if (!kIsWeb) {
      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }

    // --- 2. Khởi tạo Remote Config ---
    try {
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await remoteConfig.setDefaults({
        'welcome_message': 'Chào mừng bạn đến với UTH Todo!',
        'show_banner': true,
      });
      await remoteConfig.fetchAndActivate();
    } catch (e) {
      debugPrint('Lỗi khởi tạo Remote Config: $e');
    }

    // --- 3. Khởi tạo Firebase Cloud Messaging (Xin quyền & Nhận thông báo về Client) ---
    await initPushNotifications();
  }

  /// Xin quyền thông báo trên thiết bị Client, lấy FCM Token và lắng nghe thông báo đẩy
  Future<AuthorizationStatus> requestNotificationPermission() async {
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      notificationStatus = settings.authorizationStatus;
      debugPrint('FCM Permission Status: $notificationStatus');

      if (notificationStatus == AuthorizationStatus.authorized ||
          notificationStatus == AuthorizationStatus.provisional) {
        // Cho phép hiển thị banner thông báo ngay cả khi đang mở app (iOS/Android)
        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

        // Lấy FCM Token định danh thiết bị Client để Firebase gửi thông báo về
        // ignore: deprecated_member_use
        fcmToken = await messaging.getToken();
        debugPrint('FCM Client Token: $fcmToken');

        // Lắng nghe khi Token thay đổi
        // ignore: deprecated_member_use
        messaging.onTokenRefresh.listen((newToken) {
          fcmToken = newToken;
          debugPrint('FCM Token Refreshed: $newToken');
        });
      }
      return notificationStatus;
    } catch (e) {
      debugPrint('Lỗi xin quyền FCM: $e');
      return AuthorizationStatus.denied;
    }
  }

  /// Thiết lập toàn bộ luồng kết nối nhận thông báo từ Firebase về Client
  Future<void> initPushNotifications() async {
    try {
      // Đăng ký hàm xử lý thông báo nền (Background)
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      }

      // Xin quyền thông báo từ người dùng
      await requestNotificationPermission();

      // Kiểm tra nếu app được mở từ trạng thái tắt hoàn toàn thông qua việc bấm vào thông báo
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        receivedMessages.insert(0, initialMessage);
        _messageController.add(initialMessage);
      }

      // Lắng nghe thông báo đẩy gửi về khi người dùng đang mở app (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Nhận thông báo FCM (Foreground): ${message.notification?.title}');
        receivedMessages.insert(0, message);
        if (!_messageController.isClosed) {
          _messageController.add(message);
        }
      });

      // Lắng nghe sự kiện khi người dùng bấm vào thông báo trên thanh trạng thái để mở app
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('Người dùng mở app từ thông báo FCM: ${message.notification?.title}');
        if (!receivedMessages.any((m) => m.messageId == message.messageId)) {
          receivedMessages.insert(0, message);
        }
        if (!_messageController.isClosed) {
          _messageController.add(message);
        }
      });
    } catch (e) {
      debugPrint('Lỗi thiết lập FCM: $e');
    }
  }

  // --- Analytics Helpers ---
  Future<void> logTaskCreated(String category) async {
    await analytics.logEvent(
      name: 'create_task',
      parameters: {'category': category},
    );
  }

  Future<void> logTaskCompleted(String taskId) async {
    await analytics.logEvent(
      name: 'complete_task',
      parameters: {'task_id': taskId},
    );
  }

  Future<void> logLoginSuccess(String method) async {
    await analytics.logLogin(loginMethod: method);
  }

  // --- Remote Config Helpers ---
  String getWelcomeMessage() {
    return remoteConfig.getString('welcome_message');
  }

  bool isBannerEnabled() {
    return remoteConfig.getBool('show_banner');
  }

  // --- Storage Helper: Tải lên Avatar ---
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
  }) async {
    try {
      final ref = storage.ref().child('avatars').child('$userId.jpg');
      final uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Lỗi tải ảnh lên Storage: $e');
      return null;
    }
  }

  // --- Crashlytics Helper ---
  void recordNonFatalError(dynamic exception, StackTrace? stack) {
    if (!kIsWeb) {
      FirebaseCrashlytics.instance.recordError(exception, stack, fatal: false);
    } else {
      debugPrint('NonFatalError: $exception');
    }
  }
}
