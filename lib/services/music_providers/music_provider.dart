import '../../features/library/track.dart';

abstract interface class MusicProvider {
  TrackSource get source;
  String get name;
  String get status;
  bool get canPlay;
  Future<Uri> playbackUri(Track track);
}

class LocalMusicProvider implements MusicProvider {
  LocalMusicProvider(this.resolve);
  final String Function(String) resolve;
  @override
  TrackSource get source => TrackSource.local;
  @override
  String get name => 'On this device';
  @override
  String get status => 'Ready • no account needed';
  @override
  bool get canPlay => true;
  @override
  Future<Uri> playbackUri(Track track) async {
    if (track.source != source) throw StateError('This is not a local track.');
    return Uri.file(resolve(track.sourceId));
  }
}

/// Unconfigured providers deliberately cannot authorize or resolve audio.
class UnconfiguredProvider implements MusicProvider {
  const UnconfiguredProvider(this.source, this.name);
  @override
  final TrackSource source;
  @override
  final String name;
  @override
  String get status => 'Not configured • coming later';
  @override
  bool get canPlay => false;
  @override
  Future<Uri> playbackUri(Track track) =>
      Future.error(UnsupportedError('$name is not configured.'));
}
