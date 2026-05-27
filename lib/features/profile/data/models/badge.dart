class Badge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String? skillCategory;
  final String? unlockCondition;
  final bool isUnlocked;
  final DateTime? userUnlockedAt;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.skillCategory,
    this.unlockCondition,
    this.isUnlocked = false,
    this.userUnlockedAt,
  });

  factory Badge.fromMap(Map<String, dynamic> map) {
    return Badge(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      icon: map['icon'],
      skillCategory: map['skillCategory'],
      unlockCondition: map['unlockCondition'],
      isUnlocked: map['isUnlocked'] == 1 || map['userUnlockedAt'] != null,
      userUnlockedAt: map['userUnlockedAt'] != null 
          ? DateTime.parse(map['userUnlockedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'skillCategory': skillCategory,
      'unlockCondition': unlockCondition,
    };
  }

  Badge copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    String? skillCategory,
    String? unlockCondition,
    bool? isUnlocked,
    DateTime? userUnlockedAt,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      skillCategory: skillCategory ?? this.skillCategory,
      unlockCondition: unlockCondition ?? this.unlockCondition,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      userUnlockedAt: userUnlockedAt ?? this.userUnlockedAt,
    );
  }
}
