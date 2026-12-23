import '../../features/library/track.dart';

/// Pure queue decisions shared by the handler and its boundary tests.
class QueuePlan {
  QueuePlan(Iterable<Track> tracks, {String? selectedId})
    : tracks = List.unmodifiable(
        tracks.where((t) => t.source == TrackSource.local),
      ) {
    final found = this.tracks.indexWhere((t) => t.id == selectedId);
    initialIndex = found < 0 ? 0 : found;
  }
  final List<Track> tracks;
  late final int initialIndex;

  static int? neighbor(
    List<int> order,
    int current, {
    required bool forward,
    required bool wrap,
  }) {
    final at = order.indexOf(current);
    if (at < 0 || order.isEmpty) return null;
    final next = at + (forward ? 1 : -1);
    if (next < 0 || next >= order.length) {
      return wrap ? order[(next + order.length) % order.length] : null;
    }
    return order[next];
  }

  /// Computes the target insertion index for "Play Next".
  static int insertNextIndex(int? currentIndex, int length) {
    if (length <= 0) return 0;
    if (currentIndex == null || currentIndex < 0) return length;
    return (currentIndex + 1).clamp(0, length);
  }

  /// Reorders an item from [oldIndex] to post-removal destination [newIndex]
  /// (matching `ReorderableListView.onReorderItem`) without mutating [items].
  static List<T> reorder<T>(List<T> items, int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= items.length) return [...items];
    final target = newIndex.clamp(0, items.length - 1);
    final copy = [...items];
    final moved = copy.removeAt(oldIndex);
    copy.insert(target, moved);
    return copy;
  }

  /// Returns the [start, end) slice for tracks queued after [currentIndex],
  /// or null if there are no upcoming tracks.
  static (int, int)? upcomingRange(int? currentIndex, int length) {
    if (currentIndex == null || currentIndex < 0) return null;
    final start = currentIndex + 1;
    if (start >= length) return null;
    return (start, length);
  }
}
