import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PushNotificationService {
  PushNotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'amau_connect_updates';
  static const _channelName = 'AMAU Connect updates';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    _channelId,
    _channelName,
    description: 'Campus posts and chat messages',
    importance: Importance.high,
  );

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final FlutterLocalNotificationsPlugin _localNotifications;
  String? _currentUid;
  String? _currentFid;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  Future<void> initialize() async {
    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    _messageSubscription ??= FirebaseMessaging.onMessage.listen(_showMessage);
    _tokenSubscription ??= _messaging.onRegistered.listen((fid) {
      _currentFid = fid;
      final uid = _currentUid;
      if (uid != null) _saveToken(uid, fid);
    });
  }

  Future<void> registerUser(String uid) async {
    _currentUid = uid;
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    await _messaging.register();
  }

  Future<void> unregisterCurrentUser() async {
    final uid = _currentUid;
    if (uid == null) return;
    final fid = _currentFid;
    if (fid != null) {
      await _deviceRef(uid, fid).delete();
    }
    _currentUid = null;
    _currentFid = null;
    await _messaging.unregister();
  }

  Future<void> _saveToken(String uid, String token) {
    return _deviceRef(
      uid,
      token,
    ).set({'token': token, 'updatedAt': FieldValue.serverTimestamp()});
  }

  DocumentReference<Map<String, dynamic>> _deviceRef(String uid, String token) {
    final tokenId = base64Url.encode(utf8.encode(token)).replaceAll('=', '');
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(tokenId);
  }

  Future<void> _showMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      message.hashCode,
      notification.title ?? 'AMAU Connect',
      notification.body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Campus posts and chat messages',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Future<void> dispose() async {
    await _messageSubscription?.cancel();
    await _tokenSubscription?.cancel();
  }
}
