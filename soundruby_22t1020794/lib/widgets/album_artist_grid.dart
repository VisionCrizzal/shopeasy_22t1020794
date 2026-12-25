import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../models/album_group.dart';
import '../models/artist_group.dart';
import 'song_artwork.dart';

/// Lưới hiển thị cho danh mục `Albums`.
class AlbumGridView extends StatelessWidget {
  const AlbumGridView({
    super.key,
    required this.albums,
    required this.onAlbumTap,
  });

  final List<AlbumGroup> albums;
  final ValueChanged<AlbumGroup> onAlbumTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 960
            ? 4
            : width >= 620
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 110),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.78,
          ),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final album = albums[index];
            return _AlbumCard(
              album: album,
              onTap: () => onAlbumTap(album),
            );
          },
        );
      },
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.onTap,
  });

  final AlbumGroup album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final side = box.maxWidth < box.maxHeight
                              ? box.maxWidth
                              : box.maxHeight;
                          return SongArtwork(
                            coverBytes: album.coverBytes,
                            coverAssetPath: album.coverAssetPath,
                            size: side,
                            borderRadius: 14,
                          );
                        },
                      ),
                    ),
                    if (album.hasHiRes)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.74),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: SoundRubyColors.hiResGold
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                          child: const Text(
                            'HI-RES',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: SoundRubyColors.hiResGold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                album.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${album.artist} • ${album.songs.length} bài',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lưới hiển thị cho danh mục `Artists`.
class ArtistGridView extends StatelessWidget {
  const ArtistGridView({
    super.key,
    required this.artists,
    required this.onArtistTap,
  });

  final List<ArtistGroup> artists;
  final ValueChanged<ArtistGroup> onArtistTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 960
            ? 4
            : width >= 620
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 110),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.85,
          ),
          itemCount: artists.length,
          itemBuilder: (context, index) {
            final artist = artists[index];
            return _ArtistCard(
              artist: artist,
              onTap: () => onArtistTap(artist),
            );
          },
        );
      },
    );
  }
}

class _ArtistCard extends StatelessWidget {
  const _ArtistCard({
    required this.artist,
    required this.onTap,
  });

  final ArtistGroup artist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final side = (box.maxWidth < box.maxHeight
                              ? box.maxWidth
                              : box.maxHeight)
                          .clamp(64.0, 128.0);
                      return SongArtwork(
                        coverBytes: artist.coverBytes,
                        coverAssetPath: artist.coverAssetPath,
                        size: side,
                        borderRadius: side / 2,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${artist.albumCount} album • ${artist.songs.length} bài',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
