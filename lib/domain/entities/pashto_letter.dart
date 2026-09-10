class PashtoLetter {
  const PashtoLetter({
    required this.glyph,
    required this.latin,
    required this.pashtoName,
    required this.pashtoOnly,
  });

  final String glyph;
  final String latin;
  final String pashtoName;
  final bool pashtoOnly;

  factory PashtoLetter.fromJson(Map<String, dynamic> json) {
    return PashtoLetter(
      glyph: json['glyph'] as String,
      latin: json['latin'] as String,
      pashtoName: json['pashtoName'] as String,
      pashtoOnly: json['pashtoOnly'] as bool,
    );
  }
}
