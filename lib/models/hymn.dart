class Hymn {
  final dynamic number; // Can be int or String for entries like "628a"
  final String title;
  final int? page;

  const Hymn({
    required this.number,
    required this.title,
    this.page,
  });

  @override
  String toString() => page != null ? '$number. $title (p. $page)' : ' $title ($number)';
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Hymn && runtimeType == other.runtimeType && number == other.number;

  @override
  int get hashCode => number.hashCode;
}
