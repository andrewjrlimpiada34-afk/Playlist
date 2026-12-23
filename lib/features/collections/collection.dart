class MusicCollection {
  MusicCollection({
    required this.id,
    required this.name,
    this.cover,
    List<String> trackIds = const [],
  }) : trackIds = List.unmodifiable(trackIds);
  final String id, name;
  final String? cover;
  final List<String> trackIds;
  MusicCollection copyWith({
    String? name,
    String? cover,
    bool removeCover = false,
    List<String>? trackIds,
  }) => MusicCollection(
    id: id,
    name: name ?? this.name,
    cover: removeCover ? null : cover ?? this.cover,
    trackIds: trackIds ?? this.trackIds,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'cover': cover,
    'trackIds': trackIds,
  };
  factory MusicCollection.fromJson(Map<String, dynamic> j) => MusicCollection(
    id: j['id'] as String,
    name: j['name'] as String,
    cover: j['cover'] as String?,
    trackIds: (j['trackIds'] as List).cast<String>(),
  );
  MusicCollection reorder(int from, int to) {
    final ids = [...trackIds];
    ids.insert(to, ids.removeAt(from));
    return copyWith(trackIds: ids);
  }
}
