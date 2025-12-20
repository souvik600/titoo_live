class UserModel {
  final String id;
  final String? email;
  final String? phone;
  final String? name;
  final String? avatar;
  final String? bio;
  final String? gender;
  final String? county;
  final String? location;
  final String? privacy;
  final int? coins;
  final int? diamonds;
  final int? followers;
  final int? following;
  final bool? isVerified;
  final bool? isBanned;
  final List<String>? blacklist;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    this.email,
    this.phone,
    this.name,
    this.avatar,
    this.bio,
    this.gender,
    this.county,
    this.location,
    this.privacy,
    this.coins,
    this.diamonds,
    this.followers,
    this.following,
    this.isVerified,
    this.isBanned,
    this.blacklist,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'],
      phone: json['phone'],
      name: json['name'],
      avatar: json['avatar'],
      bio: json['bio'],
      gender: json['gender'],
      county: json['county'],
      location: json['location'],
      privacy: json['privacy'],
      coins: json['coins'],
      diamonds: json['diamonds'],
      followers: json['followers'],
      following: json['following'],
      isVerified: json['isVerified'],
      isBanned: json['isBanned'],
      blacklist: json['blacklist'] != null
          ? List<String>.from(json['blacklist'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'name': name,
      'avatar': avatar,
      'bio': bio,
      'gender': gender,
      'county': county,
      'location': location,
      'privacy': privacy,
      'coins': coins,
      'diamonds': diamonds,
      'followers': followers,
      'following': following,
      'isVerified': isVerified,
      'isBanned': isBanned,
      'blacklist': blacklist,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? phone,
    String? name,
    String? avatar,
    String? bio,
    String? gender,
    String? county,
    String? location,
    String? privacy,
    int? coins,
    int? diamonds,
    int? followers,
    int? following,
    bool? isVerified,
    bool? isBanned,
    List<String>? blacklist,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      county: county ?? this.county,
      location: location ?? this.location,
      privacy: privacy ?? this.privacy,
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      isVerified: isVerified ?? this.isVerified,
      isBanned: isBanned ?? this.isBanned,
      blacklist: blacklist ?? this.blacklist,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper getters
  String get displayName => name ?? 'User';
  String get displayBio => bio ?? 'No bio yet';
  String get displayLocation => location ?? county ?? 'Unknown';
  String get displayGender => gender ?? 'Not specified';
  String get displayEmail => email ?? 'No email';
  String get displayPhone => phone ?? 'No phone';

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email)';
  }
}