

class UserModel {
  final String id;
  final String? email;
  final String? phone;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? gender;
  final String? county;
  final String? location;
  final String? country;      // Country name
  final String? countryCode;  // Country code (e.g., "US", "IN", "KE")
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

  static const String mediaBaseUrl = 'http://188.166.176.26:4000';

  UserModel({
    required this.id,
    this.email,
    this.phone,
    this.name,
    this.avatarUrl,
    this.bio,
    this.gender,
    this.county,
    this.location,
    this.country,
    this.countryCode,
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

  /// Returns the full avatar URL with base URL prepended if needed
  String? get avatar {
    if (avatarUrl == null || avatarUrl!.isEmpty) return null;
    if (avatarUrl!.startsWith('http://') || avatarUrl!.startsWith('https://')) {
      return avatarUrl;
    }
    return '$mediaBaseUrl$avatarUrl';
  }

  /// Get country flag emoji from country code
  String? get countryFlag {
    if (countryCode == null || countryCode!.length != 2) return null;
    return countryCodeToEmoji(countryCode!);
  }

  /// Convert country code to flag emoji
  static String countryCodeToEmoji(String countryCode) {
    final int firstLetter = countryCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = countryCode.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'],
      phone: json['phone'],
      name: json['name'],
      avatarUrl: json['avatarUrl'] ?? json['avatar'],
      bio: json['bio'],
      gender: json['gender'],
      county: json['county'],
      location: json['location'],
      country: json['country'],
      countryCode: json['countryCode'],
      privacy: json['privacy'],
      coins: json['coins'],
      diamonds: json['diamonds'],
      followers: json['followers'],
      following: json['following'],
      isVerified: json['isVerified'],
      isBanned: json['banned'] ?? json['isBanned'],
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
      'avatarUrl': avatarUrl,
      'bio': bio,
      'gender': gender,
      'county': county,
      'location': location,
      'country': country,
      'countryCode': countryCode,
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
    String? avatarUrl,
    String? bio,
    String? gender,
    String? county,
    String? location,
    String? country,
    String? countryCode,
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
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      county: county ?? this.county,
      location: location ?? this.location,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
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
  String get displayName => name?.isNotEmpty == true ? name! : 'User';
  String get displayBio => bio?.isNotEmpty == true ? bio! : 'No bio yet';
  String get displayLocation => location?.isNotEmpty == true
      ? location!
      : (county?.isNotEmpty == true ? county! : 'Unknown');
  String get displayGender => gender?.isNotEmpty == true ? gender! : 'Not specified';
  String get displayEmail => email?.isNotEmpty == true ? email! : 'No email';
  String get displayPhone => phone?.isNotEmpty == true ? phone! : 'No phone';
  String get displayCountry => country?.isNotEmpty == true ? country! : 'Not set';
  bool get hasAvatar => avatar != null && avatar!.isNotEmpty;

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, country: $country, countryCode: $countryCode)';
  }
}