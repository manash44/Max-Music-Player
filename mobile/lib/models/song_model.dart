class SongModel {
  final String id;
  final String title;
  final String url; // YouTube URL or local file path
  final String thumbnail;
  final String duration;
  final bool isOffline;

  SongModel({
    required this.id,
    required this.title,
    required this.url,
    required this.thumbnail,
    required this.duration,
    this.isOffline = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'thumbnail': thumbnail,
        'duration': duration,
        'isOffline': isOffline,
      };

  factory SongModel.fromJson(Map<String, dynamic> json) => SongModel(
        id: json['id'],
        title: json['title'],
        url: json['url'],
        thumbnail: json['thumbnail'],
        duration: json['duration'],
        isOffline: json['isOffline'] ?? false,
      );
}
