import 'package:flutter_test/flutter_test.dart';
import 'package:playlist_app/features/library/track.dart';
import 'package:playlist_app/services/audio/queue_plan.dart';
import 'package:playlist_app/services/music_providers/music_provider.dart';

void main() {
  const a = Track(id: 'a', title: 'A', sourceId: 'audio/a.wav');
  const b = Track(id: 'b', title: 'B', sourceId: 'audio/b.wav');
  const remote = Track(
    id: 's',
    title: 'Remote',
    sourceId: 'spotify:track:id',
    source: TrackSource.spotify,
  );
  test(
    'Queue preserves collection order and starts at selected local track',
    () {
      final plan = QueuePlan([b, remote, a], selectedId: 'a');
      expect(plan.tracks.map((t) => t.id), ['b', 'a']);
      expect(plan.initialIndex, 1);
      expect(() => plan.tracks.add(b), throwsUnsupportedError);
    },
  );
  test('Empty and unknown selection are safe', () {
    expect(QueuePlan([]).tracks, isEmpty);
    expect(QueuePlan([a], selectedId: 'gone').initialIndex, 0);
    expect(QueuePlan.neighbor([], 0, forward: true, wrap: true), isNull);
  });
  test(
    'Next and previous follow effective shuffled order and repeat-all boundaries',
    () {
      const order = [2, 0, 1];
      expect(QueuePlan.neighbor(order, 2, forward: true, wrap: false), 0);
      expect(QueuePlan.neighbor(order, 0, forward: false, wrap: false), 2);
      expect(QueuePlan.neighbor(order, 1, forward: true, wrap: false), isNull);
      expect(QueuePlan.neighbor(order, 1, forward: true, wrap: true), 2);
      expect(QueuePlan.neighbor(order, 2, forward: false, wrap: true), 1);
      expect(QueuePlan.neighbor([0], 0, forward: true, wrap: false), isNull);
      expect(QueuePlan.neighbor([0], 0, forward: true, wrap: true), 0);
    },
  );
  test('Play-next insertion, reorder, and upcoming range calculations', () {
    expect(QueuePlan.insertNextIndex(null, 0), 0);
    expect(QueuePlan.insertNextIndex(null, 3), 3);
    expect(QueuePlan.insertNextIndex(0, 3), 1);
    expect(QueuePlan.insertNextIndex(2, 3), 3);

    expect(QueuePlan.reorder(['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
    expect(QueuePlan.reorder(['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']);

    expect(QueuePlan.upcomingRange(null, 3), isNull);
    expect(QueuePlan.upcomingRange(2, 3), isNull);
    expect(QueuePlan.upcomingRange(0, 3), (1, 3));
  });
  test('Unconfigured providers never return a playable URL', () async {
    const provider = UnconfiguredProvider(TrackSource.spotify, 'Spotify');
    expect(provider.canPlay, isFalse);
    await expectLater(provider.playbackUri(remote), throwsUnsupportedError);
  });
}
