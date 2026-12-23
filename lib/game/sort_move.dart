class SortMove {
  const SortMove(this.from, this.to);

  final int from;
  final int to;

  @override
  bool operator ==(Object other) =>
      other is SortMove && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => '$from->$to';

  List<int> toJson() => [from, to];

  factory SortMove.fromJson(List<dynamic> json) {
    return SortMove(json[0] as int, json[1] as int);
  }
}
