
class RadioStation {
  final String id;
  final String name;
  final String streamUrl;
  final String logo;
  final String slide1;
  final String slide2;
  final String slide3;
  final String description;
  final String category;
  final bool isActive;

  RadioStation({
    required this.id,
    required this.name,
    required this.streamUrl,
    required this.logo,
    required this.slide1,
    required this.slide2,
    required this.slide3,
    required this.description,
    required this.category,
    this.isActive = true,
  });

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    // La saisie dans la console Firebase est libre : on accepte tout type.
    String text(String key) => '${json[key] ?? ''}'.trim();
    return RadioStation(
      id: text('id'),
      name: text('name'),
      streamUrl: text('streamUrl'),
      logo: text('logo'),
      slide1: text('slide1'),
      slide2: text('slide2'),
      slide3: text('slide3'),
      description: text('description'),
      category: text('category'),
      isActive: text('isActive') != 'false',
    );
  }

  /// Une fiche en cours de saisie n'a pas encore de nom ou de flux.
  bool get isPlayable =>
      name.isNotEmpty && RegExp(r'^https?://.').hasMatch(streamUrl);

  /// Logo puis slides, sans doublon ni adresse invalide.
  List<String> get images => {logo, slide1, slide2, slide3}
      .where((url) => RegExp(r'^https?://.').hasMatch(url))
      .toList();

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'streamUrl': streamUrl,
      'logo': logo,
      'slide1': slide1,
      'slide2': slide2,
      'slide3': slide3,
      'description': description,
      'category': category,
      'isActive': isActive,
    };
  }

  RadioStation copyWith({
    String? id,
    String? name,
    String? streamUrl,
    String? logo,
    String? slide1,
    String? slide2,
    String? slide3,
    String? description,
    String? category,
    bool? isActive,
  }) {
    return RadioStation(
      id: id ?? this.id,
      name: name ?? this.name,
      streamUrl: streamUrl ?? this.streamUrl,
      logo: logo ?? this.logo,
      slide1: slide1 ?? this.slide1,
      slide2: slide2 ?? this.slide2,
      slide3: slide3 ?? this.slide3,
      description: description ?? this.description,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
    );
  }
}
