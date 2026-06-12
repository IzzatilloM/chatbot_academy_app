/// Helpers for YouTube thumbnails (no API key required — these are public).
abstract final class YouTubeThumbs {
  /// High-quality still for a video id. Falls back gracefully on the client
  /// if a particular resolution is missing.
  static String hq(String videoId) =>
      'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

  static String max(String videoId) =>
      'https://img.youtube.com/vi/$videoId/maxresdefault.jpg';
}
