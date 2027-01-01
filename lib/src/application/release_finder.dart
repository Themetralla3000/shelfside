import 'dart:convert';

import '../domain/album_edit.dart';
import '../domain/release.dart';
import 'download.dart';

// Searches in MusicBrainz, and the scans in the Cover Art Archive
class ReleaseFinder {
  const ReleaseFinder();

  static const _candidates = 12;

  // Only those with scans, the most complete first
  Future<List<Release>> search(String artist, String title, int tracks) async {
    final byArtist = artist.isEmpty ? '' : ' AND artist:${_quote(artist)}';
    final found = await _json(
      Uri.https('musicbrainz.org', '/ws/2/release/', {
        'query': 'release:${_quote(title)}$byArtist',
        'fmt': 'json',
        'limit': '50',
      }),
    );
    final results = (found?['releases'] as List? ?? []).cast<Map>();
    bool sameTracks(Map r) => r['track-count'] == tracks;
    final releases = await Future.wait([
      for (final r in [
        ...results.where(sameTracks),
        ...results.where((r) => !sameTracks(r)),
      ].take(_candidates))
        _withScans(r),
    ]);

    int score(Release r) =>
        (r.tracks == tracks ? 4 : 0) +
        (r.cover != null ? 4 : 0) +
        (r.booklet.isNotEmpty ? 3 : 0) +
        (r.disc != null ? 2 : 0) +
        (r.back != null ? 1 : 0);
    return releases.nonNulls.toList()
      ..sort((a, b) => score(b).compareTo(score(a)));
  }

  Future<Release?> _withScans(Map release) async {
    final Map? index;
    try {
      index = await _json(
        Uri.https('coverartarchive.org', '/release/${release['id']}'),
      );
    } catch (_) {
      return null; // The others may work
    }
    final images = (index?['images'] as List? ?? []).cast<Map>();
    if (images.isEmpty) return null;

    List<Artwork> scans(String type) {
      final all = images.where((i) => (i['types'] as List).contains(type));
      // Raw scans repeat the edited ones
      final edited = all.where((i) => !'${i['comment']}'.contains('Raw'));
      return [
        for (final i in edited.isEmpty ? all : edited)
          if (!'${i['image']}'.endsWith('.pdf'))
            Artwork(
              _secure(i['image']),
              preview: _secure(
                i['thumbnails']['500'] ?? i['thumbnails']['large'],
              ),
            ),
      ];
    }

    final media = (release['media'] as List? ?? []).cast<Map>();
    final labels = (release['label-info'] as List? ?? []).cast<Map>();
    return Release(
      title: release['title'],
      artist: [
        for (final a in (release['artist-credit'] as List? ?? []).cast<Map>())
          '${a['name']}${a['joinphrase'] ?? ''}',
      ].join(),
      year: int.tryParse('${release['date']}'.split('-').first),
      details: [
        ?media.firstOrNull?['format'],
        ?release['country'],
        ?labels.firstOrNull?['label']?['name'],
      ],
      tracks: release['track-count'] ?? 0,
      cover: scans('Front').firstOrNull,
      back: scans('Back').firstOrNull,
      disc: scans('Medium').firstOrNull,
      booklet: scans('Booklet'),
    );
  }

  Future<Map?> _json(Uri url) async {
    final bytes = await download(url);
    return bytes == null ? null : jsonDecode(utf8.decode(bytes));
  }

  String _quote(String text) => '"${text.replaceAll(RegExp(r'["\\]'), ' ')}"';
  String _secure(String url) => url.replaceFirst('http:', 'https:');
}
