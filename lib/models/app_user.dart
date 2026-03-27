import 'package:cloud_firestore/cloud_firestore.dart';

/// ユーザーモデル
class AppUser {
  final String uid;
  final String? displayName;
  final String? email;
  final String? photoURL;
  final String authProvider;
  final bool isPremium;
  final String? premiumPlan;
  final DateTime? premiumExpiresAt;
  final String? revenuecatId;
  final String? familyId;
  final int itemCount;
  final String? fcmToken;
  final bool dataContribution;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastLoginAt;

  const AppUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoURL,
    required this.authProvider,
    this.isPremium = false,
    this.premiumPlan,
    this.premiumExpiresAt,
    this.revenuecatId,
    this.familyId,
    this.itemCount = 0,
    this.fcmToken,
    this.dataContribution = true,
    required this.createdAt,
    required this.updatedAt,
    required this.lastLoginAt,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      displayName: data['displayName'],
      email: data['email'],
      photoURL: data['photoURL'],
      authProvider: data['authProvider'] ?? 'anonymous',
      isPremium: data['isPremium'] ?? false,
      premiumPlan: data['premiumPlan'],
      premiumExpiresAt: (data['premiumExpiresAt'] as Timestamp?)?.toDate(),
      revenuecatId: data['revenuecatId'],
      familyId: data['familyId'],
      itemCount: data['itemCount'] ?? 0,
      fcmToken: data['fcmToken'],
      dataContribution: data['dataContribution'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
      'authProvider': authProvider,
      'isPremium': isPremium,
      'premiumPlan': premiumPlan,
      'premiumExpiresAt': premiumExpiresAt != null
          ? Timestamp.fromDate(premiumExpiresAt!)
          : null,
      'revenuecatId': revenuecatId,
      'familyId': familyId,
      'itemCount': itemCount,
      'fcmToken': fcmToken,
      'dataContribution': dataContribution,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
    };
  }

  /// 新規匿名ユーザー作成用
  factory AppUser.anonymous(String uid) {
    final now = DateTime.now();
    return AppUser(
      uid: uid,
      authProvider: 'anonymous',
      createdAt: now,
      updatedAt: now,
      lastLoginAt: now,
    );
  }
}
