class Contact {
  const Contact({
    this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.company = '',
    this.notes = '',
    this.isFavorite = false,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String notes;
  final bool isFavorite;
  final DateTime? updatedAt;

  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  Contact copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? notes,
    bool? isFavorite,
    DateTime? updatedAt,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Contact.fromJson(Map<String, dynamic> json) {
    final String? updatedRaw = json['updated_at'] as String?;
    return Contact(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      company: json['company'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      updatedAt: updatedRaw == null ? null : DateTime.tryParse(updatedRaw),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'notes': notes,
      'is_favorite': isFavorite,
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory Contact.fromMap(Map<String, Object?> map) {
    final String? updatedRaw = map['updated_at'] as String?;
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      company: map['company'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      updatedAt: updatedRaw == null ? null : DateTime.tryParse(updatedRaw),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'notes': notes,
      'is_favorite': isFavorite ? 1 : 0,
      'updated_at':
          (updatedAt ?? DateTime.now().toUtc()).toUtc().toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Contact &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            name == other.name &&
            email == other.email &&
            phone == other.phone &&
            company == other.company &&
            notes == other.notes &&
            isFavorite == other.isFavorite;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, email, phone, company, notes, isFavorite);
}
