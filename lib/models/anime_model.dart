class Anime {
  final int malId;
  final String title;
  final String imageUrl;
  final double score;
  final String synopsis;

  Anime({
    required this.malId,
    required this.title,
    required this.imageUrl,
    required this.score,
    required this.synopsis,
  });

  factory Anime.fromJson(Map<String, dynamic> j) {
    return Anime(
      malId: j['mal_id'] ?? 0,
      title: j['title'] ?? '',
      imageUrl: j['images']?['jpg']?['image_url'] ?? '',
      score: (j['score'] != null) ? (j['score'] as num).toDouble() : 0.0,
      synopsis: j['synopsis'] ?? '',
    );
  }
}
