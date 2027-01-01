import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../application/disc_cropper.dart';
import '../application/download.dart';
import '../application/release_finder.dart';
import '../domain/album.dart';
import '../domain/album_edit.dart';
import '../domain/release.dart';
import '../service/library-service.dart';
import 'cover.dart';
import 'disc.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/dialog.dart';
import 'kit/list_row.dart';
import 'kit/page.dart';
import 'kit/pressable.dart';
import 'kit/text_input.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// Asks for a folder, and opens the album it has to add it to the library
Future<void> addAlbum(BuildContext context) async {
  final folder = await LibraryService.instance.pickFolder();
  if (folder == null) return;
  final albums = await LibraryService.instance.read(folder);
  if (!context.mounted) return;
  final album = albums.length == 1
      ? albums.single
      : await showAppDialog<Album>(
          context,
          title: albums.isEmpty ? 'There is no music here' : 'Which album?',
          children: (context) => [
            for (final album in albums)
              ListRow(
                title: album.title,
                subtitle: '${album.artist} · ${formatTracks(album.tracks)}',
                onTap: () => Navigator.pop(context, album),
              ),
          ],
        );
  if (album != null && context.mounted) editAlbum(context, album);
}

void editAlbum(BuildContext context, Album album) =>
    Navigator.push(context, pageRoute<void>(AlbumEditor(album: album)));

// The name and the images of an album, which can be found in MusicBrainz. Adds
// it to the library if it isn't there
class AlbumEditor extends StatefulWidget {
  const AlbumEditor({super.key, required this.album});

  final Album album;

  @override
  State<AlbumEditor> createState() => _AlbumEditorState();
}

class _AlbumEditorState extends State<AlbumEditor> {
  static const _images = XTypeGroup(
    label: 'Images',
    extensions: ['jpg', 'jpeg', 'png', 'webp'],
  );

  late final _album = widget.album;
  late final _isNew = !LibraryService.instance.contains(_album);

  late final _artist = TextEditingController(
    text: _album.artist == 'Unknown' ? '' : _album.artist,
  );
  late final _title = TextEditingController(text: _album.title);
  late final _year = TextEditingController(text: '${_album.year ?? ''}');

  late Artwork? _cover = _file(_album.coverPath);
  late Artwork? _back = _file(_album.backPath);
  late Artwork? _disc = _file(_album.tracks.first.discPath);
  late List<Artwork> _booklet = [..._album.booklet.map(Artwork.new)];

  List<Release>? _releases; // Null while searching
  Release? _chosen;
  String? _searchError, _error;
  String? _progress; // While saving

  Artwork? _file(String? path) => path == null ? null : Artwork(path);

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _artist.dispose();
    _title.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _releases = _searchError = null);
    try {
      final releases = await const ReleaseFinder().search(
        _artist.text.trim(),
        _title.text.trim(),
        _album.tracks.length,
      );
      if (!mounted) return;
      setState(() => _releases = releases);
      if (_isNew && _cover == null && releases.isNotEmpty) {
        await _choose(releases.first);
      }
    } catch (e) {
      debugPrint('Search failed: $e');
      if (!mounted) return;
      setState(() {
        _releases = const [];
        _searchError = 'MusicBrainz is not answering. Try again in a moment';
      });
    }
  }

  // Takes its images, and only the texts that are missing
  Future<void> _choose(Release release) async {
    setState(() {
      _chosen = release;
      _cover = release.cover ?? _cover;
      _back = release.back ?? _back;
      if (release.booklet.isNotEmpty) _booklet = release.booklet;
      if (_artist.text.isEmpty) _artist.text = release.artist;
      if (_year.text.isEmpty) _year.text = '${release.year ?? ''}';
    });
    final scan = release.disc;
    if (scan == null) return;
    try {
      // The full scan is too big only for the disc
      final url = scan.preview.replaceFirst('-500.', '-1200.');
      final bytes = await download(Uri.parse(url));
      final disc = bytes == null ? null : await cropDisc(bytes);
      if (disc == null) return;
      final cache = await getTemporaryDirectory();
      final file = File(
        p.join(cache.path, 'disc-${p.basenameWithoutExtension(url)}.png'),
      );
      await file.writeAsBytes(disc);
      if (mounted && _chosen == release) {
        setState(() => _disc = Artwork(file.path));
      }
    } catch (e) {
      debugPrint('No disc: $e'); // Keeps the one there was
    }
  }

  Future<Artwork?> _pick() async {
    final file = await openFile(acceptedTypeGroups: const [_images]);
    return file == null ? null : Artwork(file.path);
  }

  Future<void> _pickBooklet() async {
    final files = await openFiles(acceptedTypeGroups: const [_images]);
    if (files.isEmpty) return;
    final paths = [for (final file in files) file.path]..sort();
    setState(() => _booklet = [...paths.map(Artwork.new)]);
  }

  Future<void> _save() async {
    final artist = _artist.text.trim(), title = _title.text.trim();
    if (title.isEmpty) return setState(() => _error = 'It needs a title');
    setState(() {
      _error = null;
      _progress = 'Saving';
    });
    try {
      final saved = await LibraryService.instance.save(
        _album,
        AlbumEdit(
          title: title,
          artist: artist.isEmpty ? 'Unknown' : artist,
          year: int.tryParse(_year.text.trim()),
          cover: _cover,
          back: _back,
          disc: _disc,
          booklet: _booklet,
        ),
        (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (!mounted) return;
      // The pages below have the old album
      Navigator.popUntil(context, (route) => route.isFirst);
      if (saved != null) openAlbum(saved);
    } catch (e) {
      debugPrint('Cannot save: $e');
      if (!mounted) return;
      setState(() {
        _progress = null;
        _error = e is FileSystemException
            ? e.message
            : 'Some images could not be downloaded. Try again';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = _progress != null;
    return SubPage(
      title: _isNew ? 'Add album' : 'Edit album',
      child: IgnorePointer(
        ignoring: saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, AppSizes.overhang + 16),
          child: Align(
            alignment: .topLeft,
            child: Wrap(
              spacing: 48,
              runSpacing: 24,
              children: [
                SizedBox(width: AppSizes.cover, child: _artwork()),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      _Field(label: 'Title', controller: _title),
                      _Field(label: 'Artist', controller: _artist),
                      _Field(label: 'Year', controller: _year),
                      const SizedBox(height: 4),
                      Row(
                        spacing: 12,
                        children: [
                          AppButton(
                            filled: true,
                            icon: LucideIcons.check,
                            label: _isNew ? 'Add to library' : 'Save',
                            onPressed: saving ? null : _save,
                          ),
                          Expanded(
                            child: Text(
                              _progress ??
                                  _error ??
                                  formatTracks(_album.tracks),
                              style: AppText.small,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      ..._results(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _artwork() => Column(
    crossAxisAlignment: .start,
    spacing: 16,
    children: [
      _Slot(
        label: 'Cover',
        size: AppSizes.cover,
        onPick: () async {
          final cover = await _pick();
          if (cover != null) setState(() => _cover = cover);
        },
        onRemove: _cover == null ? null : () => setState(() => _cover = null),
        child: ListenableBuilder(
          listenable: Listenable.merge([_title, _artist]),
          builder: (context, _) => Cover(
            image: _cover == null ? null : _provider(_cover!),
            title: _title.text,
            artist: _artist.text,
          ),
        ),
      ),
      Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          _Slot(
            label: 'Back',
            onPick: () async {
              final back = await _pick();
              if (back != null) setState(() => _back = back);
            },
            onRemove: _back == null ? null : () => setState(() => _back = null),
            child: _thumbnail(_back),
          ),
          _Slot(
            label: 'Booklet',
            onPick: _pickBooklet,
            onRemove: _booklet.isEmpty
                ? null
                : () => setState(() => _booklet = const []),
            child: _thumbnail(_booklet.firstOrNull),
          ),
          _Slot(
            label: 'Disc',
            onPick: () async {
              final disc = await _pick();
              if (disc != null) setState(() => _disc = disc);
            },
            onRemove: _disc == null ? null : () => setState(() => _disc = null),
            child: ClipOval(
              child: Disc(
                key: ValueKey(_disc?.path),
                imagePath: _disc?.path,
                size: _Slot.small,
                spinning: false,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget? _thumbnail(Artwork? artwork) => artwork == null
      ? null
      : Image(image: _provider(artwork), fit: .cover, gaplessPlayback: true);

  // The scans are huge, only a small size is decoded
  ImageProvider _provider(Artwork artwork) => artwork.isRemote
      ? NetworkImage(artwork.preview)
      : ResizeImage(FileImage(File(artwork.path)), width: 480);

  List<Widget> _results() {
    final releases = _releases;
    return [
      Row(
        children: [
          const Expanded(child: Text('Editions', style: AppText.heading)),
          AppButton(
            icon: LucideIcons.search,
            label: 'Search again',
            onPressed: releases == null ? null : _search,
          ),
        ],
      ),
      const SizedBox(height: 4),
      if (releases == null || releases.isEmpty)
        Text(
          releases == null
              ? 'Searching in MusicBrainz'
              : _searchError ?? 'No images found for this title and artist',
          style: const TextStyle(color: AppColors.muted),
        )
      else
        for (final release in releases)
          ListRow(
            leading: SizedBox.square(
              dimension: 48,
              child: _thumbnail(
                release.cover ?? release.booklet.firstOrNull ?? release.back,
              ),
            ),
            title: [
              release.title,
              ?release.year,
              ...release.details,
            ].join(' · '),
            subtitle: [
              '${release.tracks} tracks',
              if (release.cover != null) 'cover',
              if (release.back != null) 'back',
              if (release.disc != null) 'disc',
              if (release.booklet.isNotEmpty)
                'booklet of ${release.booklet.length}',
            ].join(', '),
            selected: release == _chosen,
            trailing: release == _chosen ? const Icon(LucideIcons.check) : null,
            onTap: () => _choose(release),
          ),
    ];
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        SizedBox(width: 64, child: Text(label, style: AppText.small)),
        Expanded(
          child: TextInput(
            placeholder: label,
            color: AppColors.surface,
            controller: controller,
          ),
        ),
      ],
    ),
  );
}

// An image that can be changed or removed
class _Slot extends StatelessWidget {
  const _Slot({
    required this.label,
    this.size = small,
    required this.onPick,
    required this.onRemove,
    required this.child,
  });

  static const small = 72.0;

  final String label;
  final double size;
  final VoidCallback onPick;
  final VoidCallback? onRemove;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .start,
    children: [
      Pressable.builder(
        label: 'Choose ${label.toLowerCase()}',
        onPressed: onPick,
        builder: (active) => AnimatedOpacity(
          opacity: active ? 0.7 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: size,
            height: size,
            clipBehavior: .antiAlias,
            decoration: BoxDecoration(
              borderRadius: AppSizes.radius,
              border: child == null
                  ? Border.all(color: AppColors.highlight, width: 2)
                  : null,
            ),
            child:
                child ?? const Icon(LucideIcons.plus, color: AppColors.muted),
          ),
        ),
      ),
      const SizedBox(height: 4),
      SizedBox(
        width: size,
        child: Row(
          children: [
            Expanded(child: Text(label, maxLines: 1, style: AppText.small)),
            if (onRemove != null)
              Pressable(
                label: 'Remove ${label.toLowerCase()}',
                onPressed: onRemove,
                padding: const EdgeInsets.all(2),
                child: const Icon(LucideIcons.x, size: 14),
              ),
          ],
        ),
      ),
    ],
  );
}
