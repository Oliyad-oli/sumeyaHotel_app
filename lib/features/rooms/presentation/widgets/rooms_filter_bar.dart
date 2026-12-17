import 'package:flutter/material.dart';
import 'package:sumeya_hotel_app/core/constants/app_colors.dart';
import 'package:sumeya_hotel_app/core/constants/app_spacing.dart';
import 'package:sumeya_hotel_app/core/theme/app_typography.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/providers/rooms_provider.dart';

/// Search input, guest/balcony/availability filter chips, and price sorting controls.
class RoomsFilterBar extends StatefulWidget {
  final RoomsState state;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<RoomsGuestFilter> onGuestFilterChanged;
  final VoidCallback onToggleBalcony;
  final VoidCallback onToggleAvailable;
  final ValueChanged<RoomsSortOption> onSortChanged;
  final VoidCallback onResetFilters;

  const RoomsFilterBar({
    super.key,
    required this.state,
    required this.onSearchChanged,
    required this.onGuestFilterChanged,
    required this.onToggleBalcony,
    required this.onToggleAvailable,
    required this.onSortChanged,
    required this.onResetFilters,
  });

  @override
  State<RoomsFilterBar> createState() => _RoomsFilterBarState();
}

class _RoomsFilterBarState extends State<RoomsFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.state.searchQuery);
  }

  @override
  void didUpdateWidget(covariant RoomsFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.searchQuery != _searchController.text) {
      _searchController.text = widget.state.searchQuery;
      _searchController.selection = TextSelection.collapsed(
        offset: _searchController.text.length,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Field & Price Sort Trigger
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: widget.onSearchChanged,
                  style: AppTypography.bodyMedium(color: AppColors.slate),
                  decoration: InputDecoration(
                    hintText: 'Search room, bed type, or facility...',
                    hintStyle: AppTypography.bodyMedium(
                      color: AppColors.textMuted,
                    ).copyWith(fontSize: 13.5),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.emerald,
                      size: 20,
                    ),
                    suffixIcon: widget.state.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              widget.onSearchChanged('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.ivory,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.borderWarm),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.borderWarm),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(
                        color: AppColors.gold,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<RoomsSortOption>(
                tooltip: 'Sort rooms by price',
                initialValue: widget.state.sortOption,
                onSelected: widget.onSortChanged,
                color: AppColors.white,
                itemBuilder: (context) => RoomsSortOption.values
                    .map(
                      (opt) => PopupMenuItem<RoomsSortOption>(
                        value: opt,
                        child: Row(
                          children: [
                            Icon(
                              widget.state.sortOption == opt
                                  ? Icons.check_rounded
                                  : Icons.swap_vert_rounded,
                              size: 16,
                              color: widget.state.sortOption == opt
                                  ? AppColors.goldHover
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                opt.label,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMedium(
                                  color: AppColors.slate,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: widget.state.sortOption !=
                            RoomsSortOption.recommended
                        ? AppColors.goldPale
                        : AppColors.ivory,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: widget.state.sortOption !=
                              RoomsSortOption.recommended
                          ? AppColors.gold
                          : AppColors.borderWarm,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sort_rounded,
                        size: 18,
                        color: AppColors.emerald,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.state.sortOption == RoomsSortOption.recommended
                            ? 'Sort'
                            : widget.state.sortOption ==
                                    RoomsSortOption.priceLowToHigh
                                ? 'Low → High'
                                : 'High → Low',
                        style: AppTypography.labelSmall(
                          color: AppColors.emerald,
                        ).copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Filter Chips Strip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...RoomsGuestFilter.values.map((filter) {
                  final selected = widget.state.guestFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter.label),
                      selected: selected,
                      onSelected: (_) => widget.onGuestFilterChanged(filter),
                      selectedColor: AppColors.emerald,
                      backgroundColor: AppColors.ivory,
                      side: BorderSide(
                        color:
                            selected ? AppColors.emerald : AppColors.borderWarm,
                      ),
                      labelStyle: AppTypography.labelSmall(
                        color: selected ? AppColors.white : AppColors.emerald,
                      ).copyWith(fontSize: 12, letterSpacing: 0.1),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Balcony'),
                    selected: widget.state.balconyOnly,
                    onSelected: (_) => widget.onToggleBalcony(),
                    selectedColor: AppColors.goldPale,
                    checkmarkColor: AppColors.goldHover,
                    backgroundColor: AppColors.ivory,
                    side: BorderSide(
                      color: widget.state.balconyOnly
                          ? AppColors.gold
                          : AppColors.borderWarm,
                    ),
                    labelStyle: AppTypography.labelSmall(
                      color: widget.state.balconyOnly
                          ? AppColors.goldHover
                          : AppColors.emerald,
                    ).copyWith(fontSize: 12, letterSpacing: 0.1),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                FilterChip(
                  label: const Text('Available Now'),
                  selected: widget.state.availableOnly,
                  onSelected: (_) => widget.onToggleAvailable(),
                  selectedColor: AppColors.emeraldSoft,
                  checkmarkColor: AppColors.emerald,
                  backgroundColor: AppColors.ivory,
                  side: BorderSide(
                    color: widget.state.availableOnly
                        ? AppColors.emerald
                        : AppColors.borderWarm,
                  ),
                  labelStyle: AppTypography.labelSmall(
                    color: AppColors.emerald,
                  ).copyWith(fontSize: 12, letterSpacing: 0.1),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          if (widget.state.hasActiveFilters) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Showing ${widget.state.filteredCategories.length} of ${widget.state.allCategories.length} room categories',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium(
                      color: AppColors.textMuted,
                    ).copyWith(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: widget.onResetFilters,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.crimson,
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 14),
                  label: Text(
                    'Reset',
                    style: AppTypography.labelSmall(
                      color: AppColors.crimson,
                    ).copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
