import 'canopy_color.dart';

/// One umbrella in a level. Identity is stable for the attempt so reveals survive undo.
class UmbrellaPiece {
  const UmbrellaPiece({
    required this.id,
    required this.color,
    required this.authoredSleeved,
  });

  final int id;
  final CanopyColor color;
  final bool authoredSleeved;

  UmbrellaPiece copyWith({bool? authoredSleeved}) {
    return UmbrellaPiece(
      id: id,
      color: color,
      authoredSleeved: authoredSleeved ?? this.authoredSleeved,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'color': color.name,
        'sleeved': authoredSleeved,
      };

  factory UmbrellaPiece.fromJson(Map<String, Object?> json) {
    return UmbrellaPiece(
      id: json['id']! as int,
      color: CanopyColor.values.byName(json['color']! as String),
      authoredSleeved: json['sleeved']! as bool,
    );
  }
}
