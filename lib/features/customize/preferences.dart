enum PlaylistViewMode { list, vinyl, grid }

class Preferences {
  const Preferences({
    this.background,
    this.dimming = .55,
    this.blur = 4,
    this.palette = 0,
    this.reduceMotion = false,
    this.shuffle = false,
    this.repeat = 0,
    this.userName = '',
    this.viewMode = PlaylistViewMode.list,
    this.darkMode = false,
  });

  final String? background;
  final double dimming, blur;
  final int palette, repeat;
  final bool reduceMotion, shuffle, darkMode;
  final String userName;
  final PlaylistViewMode viewMode;

  String get displayName =>
      userName.trim().isEmpty ? 'Friend' : userName.trim();

  Preferences copyWith({
    String? background,
    bool removeBackground = false,
    double? dimming,
    double? blur,
    int? palette,
    bool? reduceMotion,
    bool? shuffle,
    int? repeat,
    String? userName,
    PlaylistViewMode? viewMode,
    bool? darkMode,
  }) => Preferences(
    background: removeBackground ? null : background ?? this.background,
    dimming: dimming ?? this.dimming,
    blur: blur ?? this.blur,
    palette: palette ?? this.palette,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    userName: userName ?? this.userName,
    viewMode: viewMode ?? this.viewMode,
    darkMode: darkMode ?? this.darkMode,
  );

  Map<String, dynamic> toJson() => {
    'background': background,
    'dimming': dimming,
    'blur': blur,
    'palette': palette,
    'reduceMotion': reduceMotion,
    'shuffle': shuffle,
    'repeat': repeat,
    'userName': userName,
    'viewMode': viewMode.name,
    'darkMode': darkMode,
  };

  factory Preferences.fromJson(Map<String, dynamic> j) {
    final rawView = j['viewMode'] as String?;
    final viewMode = PlaylistViewMode.values.firstWhere(
      (m) => m.name == rawView,
      orElse: () => PlaylistViewMode.list,
    );
    return Preferences(
      background: j['background'] as String?,
      dimming: ((j['dimming'] as num?)?.toDouble() ?? .55).clamp(.25, .9),
      blur: ((j['blur'] as num?)?.toDouble() ?? 4).clamp(0, 20),
      palette: ((j['palette'] as int?) ?? 0).clamp(0, 4),
      reduceMotion: j['reduceMotion'] as bool? ?? false,
      shuffle: j['shuffle'] as bool? ?? false,
      repeat: ((j['repeat'] as int?) ?? 0).clamp(0, 2),
      userName: (j['userName'] as String? ?? '').trim(),
      viewMode: viewMode,
      darkMode: j['darkMode'] as bool? ?? false,
    );
  }
}
