enum TrackSource { local, spotify, appleMusic }

class Track {
  const Track({
    required this.id,
    required this.title,
    this.artist = 'Unknown artist',
    this.source = TrackSource.local,
    required this.sourceId,
    this.artwork,
    this.durationMs,
  });
  final String id, title, artist, sourceId;
  final TrackSource source;
  final String? artwork;
  final int? durationMs;
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'source': source.name,
    'sourceId': sourceId,
    'artwork': artwork,
    'durationMs': durationMs,
  };
  factory Track.fromJson(Map<String, dynamic> j) => Track(
    id: j['id'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String? ?? 'Unknown artist',
    source: TrackSource.values.byName(j['source'] as String),
    sourceId: j['sourceId'] as String,
    artwork: j['artwork'] as String?,
    durationMs: j['durationMs'] as int?,
  );
}
