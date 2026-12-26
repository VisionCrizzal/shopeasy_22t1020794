import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';

/// Thanh công cụ Library cảm hứng BitSpring:
/// 4 categories dạng pill (`Albums` | `Artists` | `Tracks` | `Playlists`) +
/// `Search` + `Shuffle` + `Hi-res only` + lọc Tim + Sort + bộ đếm số bài.
class LibraryToolbar extends StatefulWidget {
  const LibraryToolbar({
    super.key,
    required this.store,
    required this.onShufflePressed,
    required this.trackCount,
  });

  final LibraryStore store;
  final VoidCallback onShufflePressed;
  final int trackCount;

  @override
  State<LibraryToolbar> createState() => _LibraryToolbarState();
}

class _LibraryToolbarState extends State<LibraryToolbar> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.store.searchQuery);
  }

  @override
  void didUpdateWidget(covariant LibraryToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isDebouncing = _searchDebounce?.isActive ?? false;
    if (!isDebouncing && _searchController.text != widget.store.searchQuery) {
      _searchController.text = widget.store.searchQuery;
      _searchController.selection = TextSelection.collapsed(
        offset: _searchController.text.length,
      );
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.isEmpty) {
      widget.store.setSearchQuery('');
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        widget.store.setSearchQuery(value);
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pillBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.04);
    final pillBorder = theme.colorScheme.outline.withValues(alpha: 0.75);

    final isNarrow = MediaQuery.sizeOf(context).width < 680;

    final categoriesPill = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: pillBg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: pillBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CategoryTabPill(
              label: 'Albums',
              selected: store.selectedCategory == LibraryCategory.albums,
              onTap: () => store.setCategory(LibraryCategory.albums),
            ),
            _CategoryTabPill(
              label: 'Artists',
              selected: store.selectedCategory == LibraryCategory.artists,
              onTap: () => store.setCategory(LibraryCategory.artists),
            ),
            _CategoryTabPill(
              label: 'Tracks',
              selected: store.selectedCategory == LibraryCategory.tracks,
              onTap: () => store.setCategory(LibraryCategory.tracks),
            ),
            _CategoryTabPill(
              label: 'Playlists',
              selected: store.selectedCategory == LibraryCategory.playlists,
              onTap: () => store.setCategory(LibraryCategory.playlists),
            ),
          ],
        ),
      ),
    );

    final searchField = SizedBox(
      width: isNarrow ? 170 : 210,
      height: 42,
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search',
          isDense: true,
          prefixIcon: const Icon(Icons.search_rounded, size: 19),
          suffixIcon: _searchController.text.isNotEmpty ||
                  store.searchQuery.isNotEmpty
              ? IconButton(
                  tooltip: 'Xóa tìm kiếm',
                  icon: const Icon(Icons.close_rounded, size: 17),
                  onPressed: () {
                    _searchDebounce?.cancel();
                    _searchController.clear();
                    store.setSearchQuery('');
                  },
                )
              : null,
          filled: true,
          fillColor: pillBg,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: pillBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(
              color: SoundRubyColors.rubyGlow,
              width: 1.4,
            ),
          ),
        ),
      ),
    );

    final actionPills = <Widget>[
      searchField,
      _ActionPillButton(
        icon: Icons.shuffle_rounded,
        label: 'Shuffle',
        onTap: widget.onShufflePressed,
        bgColor: pillBg,
        borderColor: pillBorder,
      ),
      _ActionPillButton(
        label: 'Hi-res only',
        selected: store.hiResOnly,
        onTap: store.toggleHiResOnly,
        bgColor: pillBg,
        borderColor: pillBorder,
      ),
      _IconCirclePill(
        tooltip: 'Chỉ hiện bài yêu thích',
        icon: store.favoritesOnly
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded,
        selected: store.favoritesOnly,
        onTap: store.toggleFavoritesOnly,
        bgColor: pillBg,
        borderColor: pillBorder,
      ),
      PopupMenuButton<TrackSortField>(
        tooltip: 'Sắp xếp danh sách',
        onSelected: store.setSortField,
        itemBuilder: (context) => [
          _buildSortItem(store, TrackSortField.title, 'Tên bài hát'),
          _buildSortItem(store, TrackSortField.artist, 'Nghệ sĩ'),
          _buildSortItem(store, TrackSortField.album, 'Album'),
          _buildSortItem(store, TrackSortField.duration, 'Thời lượng'),
          _buildSortItem(
            store,
            TrackSortField.quality,
            'Ưu tiên Hi-Res FLAC',
          ),
        ],
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: pillBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sort_rounded, size: 18),
              const SizedBox(width: 6),
              Text(
                _sortLabel(store.sortField),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(width: 2),
              Icon(
                store.sortAscending
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 14,
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          '${widget.trackCount} tracks',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ];

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          categoriesPill,
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < actionPills.length; i++) ...[
                  actionPills[i],
                  if (i < actionPills.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        categoriesPill,
        ...actionPills,
      ],
    );
  }

  PopupMenuItem<TrackSortField> _buildSortItem(
    LibraryStore store,
    TrackSortField field,
    String label,
  ) {
    final active = store.sortField == field;
    return PopupMenuItem<TrackSortField>(
      value: field,
      child: Row(
        children: [
          Icon(
            active
                ? (store.sortAscending
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded)
                : Icons.circle_outlined,
            size: 16,
            color: active ? SoundRubyColors.rubyGlow : null,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? SoundRubyColors.rubyGlow : null,
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(TrackSortField field) => switch (field) {
    TrackSortField.title => 'Title',
    TrackSortField.artist => 'Artist',
    TrackSortField.album => 'Album',
    TrackSortField.duration => 'Time',
    TrackSortField.quality => 'Hi-Res',
  };
}

class _CategoryTabPill extends StatelessWidget {
  const _CategoryTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : SoundRubyColors.rubyPrimary.withValues(alpha: 0.14))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: selected
                ? Border.all(
                    color: SoundRubyColors.rubyGlow.withValues(alpha: 0.45),
                  )
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? (isDark ? Colors.white : SoundRubyColors.rubyPrimary)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.label,
    required this.onTap,
    required this.bgColor,
    required this.borderColor,
    this.icon,
    this.selected = false,
  });

  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final Color bgColor;
  final Color borderColor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: selected
                ? SoundRubyColors.rubyPrimary.withValues(alpha: 0.22)
                : bgColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: selected ? SoundRubyColors.rubyGlow : borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 17,
                  color: selected ? SoundRubyColors.rubyGlow : null,
                ),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? SoundRubyColors.rubyGlow : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconCirclePill extends StatelessWidget {
  const _IconCirclePill({
    required this.tooltip,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.bgColor,
    required this.borderColor,
  });

  final String tooltip;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color bgColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? SoundRubyColors.rubyPrimary.withValues(alpha: 0.22)
                  : bgColor,
              border: Border.all(
                color: selected ? SoundRubyColors.rubyGlow : borderColor,
              ),
            ),
            child: Icon(
              icon,
              size: 19,
              color: selected ? SoundRubyColors.rubyGlow : null,
            ),
          ),
        ),
      ),
    );
  }
}
