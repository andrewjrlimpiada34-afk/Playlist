import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../../features/library/track.dart';
import '../../features/collections/collection.dart';
import '../../features/customize/preferences.dart';
import '../../features/history/history_entry.dart';

class LibraryData {
  const LibraryData({
    this.tracks = const [],
    this.collections = const [],
    this.preferences = const Preferences(),
    this.history = const [],
  });
  final List<Track> tracks;
  final List<MusicCollection> collections;
  final Preferences preferences;
  final List<HistoryEntry> history;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'tracks': tracks.map((t) => t.toJson()).toList(),
    'collections': collections.map((c) => c.toJson()).toList(),
    'preferences': preferences.toJson(),
    'history': history.map((h) => h.toJson()).toList(),
  };

  factory LibraryData.fromJson(Map<String, dynamic> j) {
    if (j['version'] != 1) {
      throw const FormatException('Unsupported library version');
    }
    final rawHistory = j['history'] as List?;
    return LibraryData(
      tracks: (j['tracks'] as List)
          .map((t) => Track.fromJson(Map<String, dynamic>.from(t)))
          .toList(),
      collections: (j['collections'] as List)
          .map((c) => MusicCollection.fromJson(Map<String, dynamic>.from(c)))
          .toList(),
      preferences: Preferences.fromJson(
        Map<String, dynamic>.from(j['preferences']),
      ),
      history: rawHistory == null
          ? const []
          : rawHistory
                .map((h) => HistoryEntry.fromJson(Map<String, dynamic>.from(h)))
                .toList(),
    );
  }
}

/// Serial writes with a flushed staging file and last-known-good backup.
class LibraryStore {
  LibraryStore(this.directory);
  final Directory directory;
  Future<void> _writes = Future.value();
  String? recoveryNotice;
  String resolve(String relative) => p.join(directory.path, relative);

  Future<LibraryData> read() async {
    await directory.create(recursive: true);
    final primary = File(resolve('library.json'));
    final backup = File(resolve('library.backup.json'));
    if (!await primary.exists() && !await backup.exists()) {
      return const LibraryData();
    }
    for (final file in [primary, backup]) {
      try {
        final data = LibraryData.fromJson(
          jsonDecode(await file.readAsString()) as Map<String, dynamic>,
        );
        if (file == backup) {
          recoveryNotice =
              'Your library was recovered from its last saved backup.';
          if (await primary.exists()) {
            await primary.rename(
              resolve(
                'library.damaged.${DateTime.now().microsecondsSinceEpoch}.json',
              ),
            );
          }
          await backup.copy(primary.path);
        }
        return data;
      } on FileSystemException {
        continue;
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      } on ArgumentError {
        continue;
      }
    }
    throw const FormatException(
      'The saved library could not be read. Your files have been kept.',
    );
  }

  Future<void> write(LibraryData data) {
    final snapshot = jsonEncode(data.toJson());
    final next = _writes.then((_) async {
      await directory.create(recursive: true);
      final target = File(resolve('library.json'));
      final staging = File(resolve('library.next.json'));
      await staging.writeAsString(snapshot, flush: true);
      if (await target.exists()) {
        await target.copy(resolve('library.backup.json'));
      }
      await staging.rename(target.path);
    });
    _writes = next.catchError((Object _) {});
    return next;
  }

  /// Streams picker content URIs as well as ordinary files into owned storage.
  Future<String> importStream(
    Stream<List<int>> bytes,
    String name,
    String folder,
  ) async {
    final relative = p.join(
      folder,
      '${DateTime.now().microsecondsSinceEpoch}${p.extension(name).toLowerCase()}',
    );
    final destination = File(resolve(relative));
    await destination.parent.create(recursive: true);
    final sink = destination.openWrite();
    try {
      await sink.addStream(bytes);
      await sink.flush();
    } finally {
      await sink.close();
    }
    return relative;
  }
}
