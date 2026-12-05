import 'package:vovofacil/theme/app_theme.dart';

class FamilyContact {
  const FamilyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.isPrimary,
  });

  final String id;
  final String name;
  final String phone;
  final bool isPrimary;

  FamilyContact copyWith({String? name, String? phone, bool? isPrimary}) {
    return FamilyContact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'isPrimary': isPrimary,
  };

  factory FamilyContact.fromJson(Map<String, dynamic> json) {
    return FamilyContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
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

  AppStateData copyWith({
    String? userName,
    bool? setupComplete,
    List<FamilyContact>? contacts,
    List<Medicine>? medicines,
    Set<String>? checkInDays,
    Set<String>? takenDoses,
    bool? voiceEnabled,
    TextSize? textSize,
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
    );
  }
}
