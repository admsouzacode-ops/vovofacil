import 'package:vovofacil/theme/app_theme.dart';

class FamilyContact {
  const FamilyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.isPrimary,
    this.whatsAppPhone,
    this.whatsAppSameAsPhone = true,
  });

  final String id;
  final String name;
  final String phone;

  /// Used only when [whatsAppSameAsPhone] is false.
  final String? whatsAppPhone;
  final bool whatsAppSameAsPhone;
  final bool isPrimary;

  /// Number opened in WhatsApp. Falls back to the phone when it is the same.
  String get whatsAppNumber {
    if (whatsAppSameAsPhone) return phone;
    final other = whatsAppPhone;
    if (other == null || other.trim().isEmpty) return phone;
    return other;
  }

  FamilyContact copyWith({
    String? name,
    String? phone,
    String? whatsAppPhone,
    bool? whatsAppSameAsPhone,
    bool? isPrimary,
    bool clearWhatsAppPhone = false,
  }) {
    return FamilyContact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      whatsAppPhone: clearWhatsAppPhone
          ? null
          : (whatsAppPhone ?? this.whatsAppPhone),
      whatsAppSameAsPhone: whatsAppSameAsPhone ?? this.whatsAppSameAsPhone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'whatsAppPhone': whatsAppPhone,
    'whatsAppSameAsPhone': whatsAppSameAsPhone,
    'isPrimary': isPrimary,
  };

  factory FamilyContact.fromJson(Map<String, dynamic> json) {
    return FamilyContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      whatsAppPhone: json['whatsAppPhone'] as String?,
      whatsAppSameAsPhone: json['whatsAppSameAsPhone'] as bool? ?? true,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }
}

class Medicine {
  const Medicine({required this.id, required this.name, required this.times});

  final String id;
  final String name;

  /// 24-hour times, `HH:mm`, sorted and unique.
  final List<String> times;

  Medicine copyWith({String? name, List<String>? times}) {
    return Medicine(
      id: id,
      name: name ?? this.name,
      times: times ?? this.times,
    );
  }

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'times': times};

  factory Medicine.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['times'];
    return Medicine(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      times: rawTimes is List
          ? [for (final time in rawTimes) time.toString()]
          : const [],
    );
  }
}

class AppStateData {
  const AppStateData({
    this.userName = '',
    this.setupComplete = false,
    this.contacts = const [],
    this.medicines = const [],
    this.checkInDays = const {},
    this.takenDoses = const {},
    this.voiceEnabled = true,
    this.textSize = TextSize.grande,
    this.sosContactId,
  });

  factory AppStateData.initial() => const AppStateData();

  final String userName;
  final bool setupComplete;
  final List<FamilyContact> contacts;
  final List<Medicine> medicines;

  /// Local calendar days (`yyyy-MM-dd`) with an "estou bem" check-in.
  final Set<String> checkInDays;

  /// `medicineId|HH:mm|yyyy-MM-dd`.
  final Set<String> takenDoses;
  final bool voiceEnabled;
  final TextSize textSize;

  /// Contact who receives the SOS call and the daily check-in.
  /// Empty means the primary contact.
  final String? sosContactId;

  AppStateData copyWith({
    String? userName,
    bool? setupComplete,
    List<FamilyContact>? contacts,
    List<Medicine>? medicines,
    Set<String>? checkInDays,
    Set<String>? takenDoses,
    bool? voiceEnabled,
    TextSize? textSize,
    String? sosContactId,
    bool clearSosContact = false,
  }) {
    return AppStateData(
      userName: userName ?? this.userName,
      setupComplete: setupComplete ?? this.setupComplete,
      contacts: contacts ?? this.contacts,
      medicines: medicines ?? this.medicines,
      checkInDays: checkInDays ?? this.checkInDays,
      takenDoses: takenDoses ?? this.takenDoses,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      textSize: textSize ?? this.textSize,
      sosContactId: clearSosContact
          ? null
          : (sosContactId ?? this.sosContactId),
    );
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'userName': userName,
    'setupComplete': setupComplete,
    'contacts': contacts.map((contact) => contact.toJson()).toList(),
    'medicines': medicines.map((medicine) => medicine.toJson()).toList(),
    'checkInDays': checkInDays.toList(),
    'takenDoses': takenDoses.toList(),
    'voiceEnabled': voiceEnabled,
    'textSize': textSize.name,
    'sosContactId': sosContactId,
  };

  factory AppStateData.fromJson(Map<String, dynamic> json) {
    List<T> listOf<T>(Object? raw, T Function(Map<String, dynamic>) decode) {
      if (raw is! List) return [];
      return [
        for (final item in raw)
          if (item is Map) decode(Map<String, dynamic>.from(item)),
      ];
    }

    Set<String> stringSet(Object? raw) {
      if (raw is! List) return {};
      return {for (final item in raw) item.toString()};
    }

    return AppStateData(
      userName: json['userName'] as String? ?? '',
      setupComplete: json['setupComplete'] as bool? ?? false,
      contacts: listOf(json['contacts'], FamilyContact.fromJson),
      medicines: listOf(json['medicines'], Medicine.fromJson),
      checkInDays: stringSet(json['checkInDays']),
      takenDoses: stringSet(json['takenDoses']),
      voiceEnabled: json['voiceEnabled'] as bool? ?? true,
      textSize: TextSize.parse(json['textSize'] as String?),
      sosContactId: json['sosContactId'] as String?,
    );
  }
}
