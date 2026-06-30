class VideoModel {
  final int id;
  final String titre;
  final String description;
  final int dureeSecondes;
  final String categorie;
  final List<String> tags;
  final String vignetteUrl;
  final String typeSource;
  final String urlLecture;

  VideoModel({
    required this.id,
    required this.titre,
    required this.description,
    required this.dureeSecondes,
    required this.categorie,
    required this.tags,
    required this.vignetteUrl,
    required this.typeSource,
    required this.urlLecture,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] ?? 0,
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      dureeSecondes: json['dureeSecondes'] ?? 0,
      categorie: json['categorie'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      vignetteUrl: json['vignetteUrl'] ?? '',
      typeSource: json['typeSource'] ?? '',
      urlLecture: json['urlLecture'] ?? '',
    );
  }
}
