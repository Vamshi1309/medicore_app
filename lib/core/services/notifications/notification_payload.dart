import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Kinds of push notification the app knows how to route.
///
/// [wireName] is the value the backend sends in the `type` data field.
enum NotificationType {
  appointment('appointment'),
  labReport('lab_report'),
  radiologyReport('radiology_report'),
  prescription('prescription'),
  inventory('inventory'),
  general('general');

  const NotificationType(this.wireName);

  final String wireName;

  /// Unknown or missing values fall back to [general] so a newer backend
  /// never crashes an older app.
  static NotificationType fromWire(Object? value) {
    for (final type in values) {
      if (type.wireName == value) return type;
    }
    return general;
  }
}

/// Routing information carried in a notification's data payload.
///
/// Holds only identifiers, never medical content, so it is safe to keep in
/// the local notification payload.
@immutable
class NotificationPayload {
  const NotificationPayload({required this.type, this.id});

  final NotificationType type;

  /// Id of the related entity (appointment id, report id, ...), if any.
  final String? id;

  static const _typeKey = 'type';
  static const _idKey = 'id';

  factory NotificationPayload.fromData(Map<String, dynamic> data) {
    final rawId = data[_idKey];
    final id = rawId?.toString().trim();
    return NotificationPayload(
      type: NotificationType.fromWire(data[_typeKey]),
      id: (id == null || id.isEmpty) ? null : id,
    );
  }

  /// Decodes a payload produced by [encode]. Returns null for anything
  /// malformed instead of throwing.
  static NotificationPayload? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return NotificationPayload.fromData(decoded);
    } on FormatException {
      return null;
    }
  }

  Map<String, String> toData() => {
    _typeKey: type.wireName,
    _idKey: ?id,
  };

  String encode() => jsonEncode(toData());

  @override
  bool operator ==(Object other) =>
      other is NotificationPayload && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => 'NotificationPayload(type: ${type.wireName})';
}
