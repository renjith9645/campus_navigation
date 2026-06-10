import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final AudioPlayer _audioPlayer = AudioPlayer();

  static const String channelId = 'bin_alerts_channel_v4';
  static const String channelName = 'Bin Full Alerts';
  static const String channelDescription =
      'Notifications for when the bin is full';

  bool _firebaseInitialized = false;

  Future<void> initialize() async {
    // 1. Initialize Firebase
    // Note: Requires google-services.json / GoogleService-Info.plist
    print("Starting NotificationService initialization...");
    try {
      await Firebase.initializeApp();
      print("Firebase initialized.");
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );
      _firebaseInitialized = true;
    } catch (e) {
      print("Firebase initialization skipped or failed: $e");
    }

    // 2. Initialize Local Notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print("Notification tapped: ${response.payload}");
        stopAlertSound();
      },
    );
    print("Notification plugin initialized.");

    // 3. Create Android Notification Channel (Required for custom sound/importance)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.max,
      playSound: false, // We handle sound via AudioPlayer for looping
    );

    final androidPlugin = _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      print("Creating/Updating Android channel: $channelId");
      await androidPlugin.createNotificationChannel(channel);
      print("Android channel created successfully.");
    } else {
      print(
        "CRITICAL Warning: Android plugin NOT found during channel creation!",
      );
    }

    // 4. Request FCM Permission
    print("Requesting FCM permissions...");
    if (_firebaseInitialized) {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // 5. Request Android 13+ Local Notification Permission
    print("Requesting Android 13+ local notification permission...");
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    final bool? granted = await androidImplementation
        ?.requestNotificationsPermission();
    print("Local notification permission granted: $granted");

    print("NotificationService initialization COMPLETED.");
    // 6. Handle Foreground FCM Messages
    if (_firebaseInitialized) {
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Got a message whilst in the foreground!');
        if (message.notification != null) {
          showLocalNotification(
            title: message.notification!.title ?? 'Alert',
            body: message.notification!.body ?? 'Bin is full!',
          );
        }
      });
    }
  }

  /// Start looping the alert sound.
  Future<void> _playAlertSound() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('alert_sound.mp3'));
      print("Alert sound looping started.");
    } catch (e) {
      print("AudioPlayer failed to play alert sound: $e");
    }
  }

  /// Stop the looping alert sound.
  void stopAlertSound() {
    _audioPlayer.stop();
    print("Alert sound stopped.");
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    // Start looping the alert sound until notification is tapped
    await _playAlertSound();

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.max,
          priority: Priority.max,
          playSound: false, // Sound is handled by AudioPlayer loop
          enableVibration: true,
          fullScreenIntent: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'alert_sound.aiff',
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    print("Showing notification: $title - $body using channel: $channelId");
    final int id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _localNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
    print("Notification.show() called with ID: $id");
  }
}
