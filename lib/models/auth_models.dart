class SocialLoginConfig {
  final String id;
  final String provider; // 'google', 'apple', 'facebook', 'phone'
  final String clientId;
  final String? clientSecret;
  final String? additionalConfig; // JSON string for extra config
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SocialLoginConfig({
    required this.id,
    required this.provider,
    required this.clientId,
    this.clientSecret,
    this.additionalConfig,
    this.isEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SocialLoginConfig.fromJson(Map<String, dynamic> json) {
    return SocialLoginConfig(
      id: json['id'] as String,
      provider: json['provider'] as String,
      clientId: json['client_id'] as String,
      clientSecret: json['client_secret'] as String?,
      additionalConfig: json['additional_config'] as String?,
      isEnabled: json['is_enabled'] as bool? ?? true,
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
      'additional_config': additionalConfig,
      'is_enabled': isEnabled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class UserTicket {
  final String id;
  final String ticketNumber;
  final String qrCode;
  final String? nfcId;
  final String ticketType;
  final String holderName;
  final String holderEmail;
  final String? holderPhone;
  final bool isActivated;
  final DateTime? activatedAt;
  final String? userId; // Connected user ID after activation
  final DateTime validFrom;
  final DateTime validTo;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserTicket({
    required this.id,
    required this.ticketNumber,
    required this.qrCode,
    this.nfcId,
    required this.ticketType,
    required this.holderName,
    required this.holderEmail,
    this.holderPhone,
    this.isActivated = false,
    this.activatedAt,
    this.userId,
    required this.validFrom,
    required this.validTo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserTicket.fromJson(Map<String, dynamic> json) {
    return UserTicket(
      id: json['id'] as String,
      ticketNumber: json['ticket_number'] as String,
      qrCode: json['qr_code'] as String,
      nfcId: json['nfc_id'] as String?,
      ticketType: json['ticket_type'] as String,
      holderName: json['holder_name'] as String,
      holderEmail: json['holder_email'] as String,
      holderPhone: json['holder_phone'] as String?,
      isActivated: json['is_activated'] as bool? ?? false,
      activatedAt: json['activated_at'] != null 
          ? DateTime.parse(json['activated_at'] as String)
          : null,
      userId: json['user_id'] as String?,
      validFrom: DateTime.parse(json['valid_from'] as String),
      validTo: DateTime.parse(json['valid_to'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_number': ticketNumber,
      'qr_code': qrCode,
      'nfc_id': nfcId,
      'ticket_type': ticketType,
      'holder_name': holderName,
      'holder_email': holderEmail,
      'holder_phone': holderPhone,
      'is_activated': isActivated,
      'activated_at': activatedAt?.toIso8601String(),
      'user_id': userId,
      'valid_from': validFrom.toIso8601String(),
      'valid_to': validTo.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
