// UserModel represents a user's profile stored in Firestore at users/{uid}.
// Includes preferences and simple stats for the app. Equatable for value semantics.

import 'package:equatable/equatable.dart';

class UserPreferences extends Equatable {
  final String localeCode; // e.g., 'ar' or 'en'
  final String region; // e.g., 'USA','EU','ASIA'
  final bool notificationsEnabled;
  final String themeMode; // 'system' | 'light' | 'dark'
  final bool analyticsSharing;

  const UserPreferences({
    this.localeCode = 'ar',
    this.region = 'USA',
    this.notificationsEnabled = true,
    this.themeMode = 'system',
    this.analyticsSharing = true,
  });

  UserPreferences copyWith({
    String? localeCode,
    String? region,
    bool? notificationsEnabled,
    String? themeMode,
    bool? analyticsSharing,
  }) {
    return UserPreferences(
      localeCode: localeCode ?? this.localeCode,
      region: region ?? this.region,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      themeMode: themeMode ?? this.themeMode,
      analyticsSharing: analyticsSharing ?? this.analyticsSharing,
    );
  }

  Map<String, dynamic> toJson() => {
        'localeCode': localeCode,
        'region': region,
        'notificationsEnabled': notificationsEnabled,
        'themeMode': themeMode,
        'analyticsSharing': analyticsSharing,
      };

  factory UserPreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserPreferences();
    return UserPreferences(
      localeCode: json['localeCode'] as String? ?? 'ar',
      region: json['region'] as String? ?? 'USA',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      themeMode: json['themeMode'] as String? ?? 'system',
      analyticsSharing: json['analyticsSharing'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [localeCode, region, notificationsEnabled, themeMode, analyticsSharing];
}

class UserStats extends Equatable {
  final int decodesCount;
  final int pdfsGenerated;

  const UserStats({
    this.decodesCount = 0,
    this.pdfsGenerated = 0,
  });

  UserStats copyWith({
    int? decodesCount,
    int? pdfsGenerated,
  }) {
    return UserStats(
      decodesCount: decodesCount ?? this.decodesCount,
      pdfsGenerated: pdfsGenerated ?? this.pdfsGenerated,
    );
  }

  Map<String, dynamic> toJson() => {
        'decodesCount': decodesCount,
        'pdfsGenerated': pdfsGenerated,
      };

  factory UserStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserStats();
    return UserStats(
      decodesCount: (json['decodesCount'] as num?)?.toInt() ?? 0,
      pdfsGenerated: (json['pdfsGenerated'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [decodesCount, pdfsGenerated];
}

class UserModel extends Equatable {
  final String uid;
  final String? name;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final UserPreferences preferences;
  final UserStats stats;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    this.name,
    this.email,
    this.phone,
    this.photoUrl,
    this.preferences = const UserPreferences(),
    this.stats = const UserStats(),
    this.isAdmin = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    UserPreferences? preferences,
    UserStats? stats,
    bool? isAdmin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'preferences': preferences.toJson(),
        'stats': stats.toJson(),
        'isAdmin': isAdmin,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photoUrl'] as String?,
      preferences: UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>?),
      stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>?),
      isAdmin: json['isAdmin'] as bool? ?? false,
      createdAt: _fromTs(json['createdAt']),
      updatedAt: _fromTs(json['updatedAt']),
    );
  }

  static DateTime _fromTs(dynamic v) {
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
    // Note: Firestore Timestamps should be converted at service layer if needed.
  }

  @override
  List<Object?> get props => [uid, email, phone, isAdmin, preferences, stats, updatedAt];
}
