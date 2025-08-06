class SocialLoginConfig {
  final String id;
  final String provider; // 'google', 'apple', 'facebook', 'phone'
  final String clientId;
  final String? clientSecret;
  final String? redirectUrl;
  final bool isEnabled;
  final Map<String, dynamic>? additionalConfig;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SocialLoginConfig({
    required this.id,
    required this.provider,
    required this.clientId,
    this.clientSecret,
    this.redirectUrl,
    this.isEnabled = true,
    this.additionalConfig,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SocialLoginConfig.fromJson(Map<String, dynamic> json) {
    return SocialLoginConfig(
      id: json['id'] as String,
      provider: json['provider'] as String,
      clientId: json['client_id'] as String,
      clientSecret: json['client_secret'] as String?,
      redirectUrl: json['redirect_url'] as String?,
      isEnabled: json['is_enabled'] as bool? ?? true,
      additionalConfig: json['additional_config'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider': provider,
      'client_id': clientId,
      'client_secret': clientSecret,
      'redirect_url': redirectUrl,
      'is_enabled': isEnabled,
      'additional_config': additionalConfig,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SocialLoginConfig copyWith({
    String? id,
    String? provider,
    String? clientId,
    String? clientSecret,
    String? redirectUrl,
    bool? isEnabled,
    Map<String, dynamic>? additionalConfig,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SocialLoginConfig(
      id: id ?? this.id,
      provider: provider ?? this.provider,
      clientId: clientId ?? this.clientId,
      clientSecret: clientSecret ?? this.clientSecret,
      redirectUrl: redirectUrl ?? this.redirectUrl,
      isEnabled: isEnabled ?? this.isEnabled,
      additionalConfig: additionalConfig ?? this.additionalConfig,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SocialLoginConfig &&
        other.id == id &&
        other.provider == provider &&
        other.clientId == clientId &&
        other.clientSecret == clientSecret &&
        other.redirectUrl == redirectUrl &&
        other.isEnabled == isEnabled &&
        other.additionalConfig == additionalConfig &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      provider,
      clientId,
      clientSecret,
      redirectUrl,
      isEnabled,
      additionalConfig,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'SocialLoginConfig(id: $id, provider: $provider, isEnabled: $isEnabled)';
  }
}

class UserTicket {
  final String id;
  final String userId;
  final String ticketType;
  final String qrCode;
  final String? nfcId;
  final bool isActivated;
  final DateTime? activatedAt;
  final String? activationLocation;
  final Map<String, dynamic>? ticketData;
  final DateTime validFrom;
  final DateTime validUntil;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserTicket({
    required this.id,
    required this.userId,
    required this.ticketType,
    required this.qrCode,
    this.nfcId,
    this.isActivated = false,
    this.activatedAt,
    this.activationLocation,
    this.ticketData,
    required this.validFrom,
    required this.validUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserTicket.fromJson(Map<String, dynamic> json) {
    return UserTicket(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      ticketType: json['ticket_type'] as String,
      qrCode: json['qr_code'] as String,
      nfcId: json['nfc_id'] as String?,
      isActivated: json['is_activated'] as bool? ?? false,
      activatedAt: json['activated_at'] != null 
          ? DateTime.parse(json['activated_at'] as String)
          : null,
      activationLocation: json['activation_location'] as String?,
      ticketData: json['ticket_data'] as Map<String, dynamic>?,
      validFrom: DateTime.parse(json['valid_from'] as String),
      validUntil: DateTime.parse(json['valid_until'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ticket_type': ticketType,
      'qr_code': qrCode,
      'nfc_id': nfcId,
      'is_activated': isActivated,
      'activated_at': activatedAt?.toIso8601String(),
      'activation_location': activationLocation,
      'ticket_data': ticketData,
      'valid_from': validFrom.toIso8601String(),
      'valid_until': validUntil.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserTicket copyWith({
    String? id,
    String? userId,
    String? ticketType,
    String? qrCode,
    String? nfcId,
    bool? isActivated,
    DateTime? activatedAt,
    String? activationLocation,
    Map<String, dynamic>? ticketData,
    DateTime? validFrom,
    DateTime? validUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserTicket(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ticketType: ticketType ?? this.ticketType,
      qrCode: qrCode ?? this.qrCode,
      nfcId: nfcId ?? this.nfcId,
      isActivated: isActivated ?? this.isActivated,
      activatedAt: activatedAt ?? this.activatedAt,
      activationLocation: activationLocation ?? this.activationLocation,
      ticketData: ticketData ?? this.ticketData,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isValid {
    final now = DateTime.now();
    return now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserTicket &&
        other.id == id &&
        other.userId == userId &&
        other.ticketType == ticketType &&
        other.qrCode == qrCode &&
        other.nfcId == nfcId &&
        other.isActivated == isActivated &&
        other.activatedAt == activatedAt &&
        other.activationLocation == activationLocation &&
        other.ticketData == ticketData &&
        other.validFrom == validFrom &&
        other.validUntil == validUntil &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      ticketType,
      qrCode,
      nfcId,
      isActivated,
      activatedAt,
      activationLocation,
      ticketData,
      validFrom,
      validUntil,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserTicket(id: $id, ticketType: $ticketType, isActivated: $isActivated, isValid: $isValid)';
  }
}
