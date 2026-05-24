class RewardAction {
  final String id;
  final String label;
  final int points;
  final String icon;
  final bool active;
  final bool hidden;
  final int order;

  RewardAction({
    required this.id,
    required this.label,
    required this.points,
    required this.icon,
    required this.active,
    required this.hidden,
    required this.order,
  });

  bool get isPositive => points > 0;
  bool get isNegative => points < 0;

  factory RewardAction.fromMap(Map<String, dynamic> map, String id) {
    return RewardAction(
      id: id,
      label: map['label'] ?? '',
      points: map['points'] ?? 0,
      icon: map['icon'] ?? 'circle',
      active: map['active'] ?? true,
      hidden: map['hidden'] ?? false,
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'points': points,
      'icon': icon,
      'active': active,
      'hidden': hidden,
      'order': order,
    };
  }

  RewardAction copyWith({
    String? id,
    String? label,
    int? points,
    String? icon,
    bool? active,
    bool? hidden,
    int? order,
  }) {
    return RewardAction(
      id: id ?? this.id,
      label: label ?? this.label,
      points: points ?? this.points,
      icon: icon ?? this.icon,
      active: active ?? this.active,
      hidden: hidden ?? this.hidden,
      order: order ?? this.order,
    );
  }
}
