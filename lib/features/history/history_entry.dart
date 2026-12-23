class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.trackId,
    required this.title,
    required this.artist,
    this.artwork,
    required this.playedAt,
  });

  final String id;
  final String trackId;
  final String title;
  final String artist;
  final String? artwork;
  final DateTime playedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'trackId': trackId,
    'title': title,
    'artist': artist,
    'artwork': artwork,
    'playedAt': playedAt.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    id: j['id'] as String,
    trackId: j['trackId'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String? ?? 'Unknown artist',
    artwork: j['artwork'] as String?,
    playedAt: DateTime.parse(j['playedAt'] as String),
  );
}
