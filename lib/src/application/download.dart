import 'dart:io';
import 'dart:typed_data';

final _client = HttpClient()
  ..userAgent = 'cd-music-player/1.0'
  ..connectionTimeout = const Duration(seconds: 15)
  ..maxConnectionsPerHost = 4;

// Null if it doesn't exist
Future<Uint8List?> download(Uri url) async {
  for (var attempt = 1; ; attempt++) {
    var busy = false;
    try {
      final response = await (await _client.getUrl(url)).close();
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        if (response.statusCode == HttpStatus.notFound) return null;
        busy = response.statusCode == HttpStatus.serviceUnavailable;
        throw HttpException('Status ${response.statusCode}', uri: url);
      }
      final bytes = BytesBuilder(copy: false);
      await response.forEach(bytes.add).timeout(const Duration(minutes: 2));
      return bytes.takeBytes();
    } catch (_) {
      // MusicBrainz is often busy, and asks to try again after a second
      if (attempt == (busy ? 8 : 3)) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    }
  }
}
