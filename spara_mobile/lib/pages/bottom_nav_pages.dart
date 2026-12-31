import 'package:flutter/material.dart';

import '../models/facility_model.dart';
import '../services/api_client.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/app_pagination.dart';
import '../widgets/facility_image.dart';
import '../widgets/page_header.dart';

const _teal = Color(0xFF08766C);
const _pageBackground = AppColors.pageBackground;

class FacilitySearchPage extends StatefulWidget {
  const FacilitySearchPage({
    super.key,
    required this.onFacilitySelected,
    this.refreshSignal,
    this.onOpenProfile,
  });

  final Future<void> Function(Facility facility) onFacilitySelected;
  final Listenable? refreshSignal;
  final VoidCallback? onOpenProfile;

  @override
  State<FacilitySearchPage> createState() => _FacilitySearchPageState();
}

class _FacilitySearchPageState extends State<FacilitySearchPage> {
  static const int _itemsPerPage = 8;

  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'Semua';
  String _building = 'Semua';
  String _floor = 'Semua';
  final Set<String> _selectedRoomFacilities = {};
  int _page = 1;

  int _pageCountFor(int total) =>
      (total / _itemsPerPage).ceil().clamp(1, 999).toInt();

  List<Facility> _facilities = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.refreshSignal?.addListener(_onExternalRefresh);
    _loadFacilities();
  }

  @override
  void didUpdateWidget(covariant FacilitySearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal) {
      oldWidget.refreshSignal?.removeListener(_onExternalRefresh);
      widget.refreshSignal?.addListener(_onExternalRefresh);
    }
  }

  void _onExternalRefresh() {
    if (mounted) _loadFacilities(silent: true);
  }

  Future<void> _loadFacilities({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final facilities = await SparaApi.instance.getFacilities();
      if (!mounted) return;
      setState(() {
        _facilities = facilities;
        _isLoading = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (!silent || _facilities.isEmpty) _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (!silent || _facilities.isEmpty) {
          _error = 'Gagal memuat data fasilitas.';
        }
        _isLoading = false;
      });
    }
  }

  int get _activeFilterCount {
    if (_category == 'Semua') return 0;
    if (_category != 'Ruangan') return 1;
    return 1 +
        (_building == 'Semua' ? 0 : 1) +
        (_floor == 'Semua' ? 0 : 1) +
        _selectedRoomFacilities.length;
  }

  List<Facility> get _rooms =>
      _facilities.where((f) => f.type == 'Ruangan').toList();

  List<String> get _buildingOptions {
    final buildings = _rooms
        .map((f) => f.building.trim())
        .where((b) => b.isNotEmpty && b != '-')
        .toSet()
        .toList()
      ..sort();
    return ['Semua', ...buildings];
  }

  List<String> _floorOptionsFor(String building) {
    final floors = _rooms
        .where((f) => building == 'Semua' || f.building.trim() == building)
        .map((f) => f.floor.trim())
        .where((fl) => fl.isNotEmpty && fl != '-')
        .toSet()
        .toList()
      ..sort();
    return ['Semua', ...floors];
  }

  List<String> get _roomFacilityOptions {
    final seen = <String, String>{};
    for (final room in _rooms) {
      for (final item in room.facilities) {
        final trimmed = item.trim();
        if (trimmed.isEmpty) continue;
        seen.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
      }
    }
    final list = seen.values.toList()..sort();
    return list;
  }

  List<Facility> get _results {
    final query = _query.trim().toLowerCase();
    return _facilities.where((f) {
      if (_category != 'Semua' && f.type != _category) return false;
      if (_category == 'Ruangan') {
        if (_building != 'Semua' && f.building.trim() != _building) {
          return false;
        }
        if (_floor != 'Semua' && f.floor.trim() != _floor) {
          return false;
        }
        if (_selectedRoomFacilities.isNotEmpty) {
          final roomTags = f.facilities
              .map((item) => item.trim().toLowerCase())
              .toList();
          for (final requiredTag in _selectedRoomFacilities) {
            final needle = requiredTag.toLowerCase();
            if (!roomTags.any((tag) => tag.contains(needle))) {
              return false;
            }
          }
        }
      }
      if (query.isEmpty) return true;
      return f.name.toLowerCase().contains(query) ||
          f.id.toLowerCase().contains(query) ||
          f.type.toLowerCase().contains(query) ||
          f.building.toLowerCase().contains(query) ||
          f.floor.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    widget.refreshSignal?.removeListener(_onExternalRefresh);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final pageCount = _pageCountFor(results.length);
    final page = _page.clamp(1, pageCount).toInt();
    final visible = results
        .skip((page - 1) * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();

    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'Pencarian',
              subtitle: 'Temuan ruangan atau peralatan yang ingin anda pakai!',
              onOpenProfile: widget.onOpenProfile,
            ),
            _buildSearchRow(),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Text(
                'Hasil Pencarian',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _EmptyState(
                          icon: Icons.cloud_off,
                          title: 'Gagal memuat data',
                          message: _error!,
                          actionLabel: 'Coba lagi',
                          onAction: _loadFacilities,
                        )
                      : visible.isEmpty
                          ? const _EmptyState(
                              icon: Icons.search_off,
                              title: 'Fasilitas tidak ditemukan',
                              message: 'Coba kata kunci lain atau ubah filter.',
                            )
                          : RefreshIndicator(
                              onRefresh: _loadFacilities,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  12,
                                  20,
                                  20,
                                ),
                                itemCount: visible.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) =>
                                    _SearchResultCard(
                                      facility: visible[index],
                                      onTap: () =>
                                          widget.onFacilitySelected(
                                            visible[index],
                                          ),
                                    ),
                              ),
                            ),
            ),
            if (!_isLoading && _error == null && results.isNotEmpty)
              AppPagination(
                currentPage: page,
                pageCount: pageCount,
                totalItems: results.length,
                itemLabel: 'fasilitas',
                keyPrefix: 'search',
                dockedBottom: true,
                onPageChanged: (nextPage) => setState(() => _page = nextPage),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchRow() {
    final count = _activeFilterCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {
                _query = value;
                _page = 1;
              }),
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Cari nama fasilitas, ID, atau lokasi',
                hintStyle: const TextStyle(fontSize: 13),
                prefixIcon: const Icon(Icons.search, size: 22),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _page = 1;
                          });
                        },
                        icon: const Icon(Icons.close, size: 20),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: const Color(0xFFD34E4E),
            child: Material(
              color: _teal,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const ValueKey('open-search-filter'),
                borderRadius: BorderRadius.circular(14),
                onTap: _openFilterSheet,
                child: Tooltip(
                  message: 'Filter fasilitas',
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.tune,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilterSheet() async {
    var draftCategory = _category;
    var draftBuilding = _building;
    var draftFloor = _floor;
    final draftRoomFacilities = Set<String>.from(_selectedRoomFacilities);
    final buildingOptions = _buildingOptions;
    final roomFacilityOptions = _roomFacilityOptions;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) {
          Widget chip({
            required String label,
            required bool selected,
            required VoidCallback onTap,
            IconData? icon,
          }) {
            return ChoiceChip(
              avatar: icon == null
                  ? null
                  : Icon(
                      icon,
                      size: 18,
                      color: selected ? Colors.white : _teal,
                    ),
              label: Text(label),
              selected: selected,
              onSelected: (_) => onTap(),
              showCheckmark: false,
              selectedColor: _teal,
              backgroundColor: const Color(0xFFF1F4F2),
              side: BorderSide.none,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textDark,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }

          Widget sectionTitle(String text) => Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 6),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          );

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                16 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filter fasilitas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setSheet(() {
                          draftCategory = 'Semua';
                          draftBuilding = 'Semua';
                          draftFloor = 'Semua';
                          draftRoomFacilities.clear();
                        }),
                        style: TextButton.styleFrom(foregroundColor: _teal),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  sectionTitle('Kategori'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in ['Semua', 'Ruangan', 'Peralatan'])
                        chip(
                          label: option,
                          icon: option == 'Ruangan'
                              ? AppIcons.room
                              : option == 'Peralatan'
                                  ? AppIcons.equipment
                                  : null,
                          selected: draftCategory == option,
                          onTap: () => setSheet(() {
                            draftCategory = option;
                            if (option != 'Ruangan') {
                              draftBuilding = 'Semua';
                              draftFloor = 'Semua';
                              draftRoomFacilities.clear();
                            }
                          }),
                        ),
                    ],
                  ),
                  if (draftCategory == 'Ruangan') ...[
                    if (buildingOptions.length > 1) ...[
                      sectionTitle('Gedung'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in buildingOptions)
                            chip(
                              label: option,
                              icon: option == 'Semua' ? null : AppIcons.building,
                              selected: draftBuilding == option,
                              onTap: () => setSheet(() {
                                draftBuilding = option;
                                final validFloors = _floorOptionsFor(option);
                                if (!validFloors.contains(draftFloor)) {
                                  draftFloor = 'Semua';
                                }
                              }),
                            ),
                        ],
                      ),
                    ],
                    if (_floorOptionsFor(draftBuilding).length > 1) ...[
                      sectionTitle('Lantai'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in _floorOptionsFor(draftBuilding))
                            chip(
                              label: option,
                              selected: draftFloor == option,
                              onTap: () => setSheet(() => draftFloor = option),
                            ),
                        ],
                      ),
                    ],
                    if (roomFacilityOptions.isNotEmpty) ...[
                      sectionTitle('Fasilitas Utama Ruangan'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in roomFacilityOptions)
                            chip(
                              label: option,
                              selected: draftRoomFacilities.contains(option),
                              onTap: () => setSheet(() {
                                if (!draftRoomFacilities.remove(option)) {
                                  draftRoomFacilities.add(option);
                                }
                              }),
                            ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => setState(() {
                        _category = draftCategory;
                        if (draftCategory == 'Ruangan') {
                          _building = draftBuilding;
                          _floor = draftFloor;
                          _selectedRoomFacilities
                            ..clear()
                            ..addAll(draftRoomFacilities);
                        } else {
                          _building = 'Semua';
                          _floor = 'Semua';
                          _selectedRoomFacilities.clear();
                        }
                        _page = 1;
                        Navigator.pop(context);
                      }),
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Terapkan filter'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.facility, required this.onTap});

  final Facility facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        key: ValueKey('search-facility-${facility.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 72,
                height: 72,
                child: _buildThumbnail(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    facility.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _StatusBadge(status: facility.status),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.forFacilityType(facility.type),
                              size: 11,
                              color: _teal,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              facility.type,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: _teal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      _locationLabel(AppIcons.building, facility.building),
                      _locationLabel(AppIcons.floor, facility.floor),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return FacilityImage(
      facility: facility,
      width: 72,
      height: 72,
      iconSize: 30,
      placeholderBackgroundColor: const Color(0xFFE3F1EE),
      placeholderIconColor: _teal,
    );
  }

  Widget _locationLabel(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade600),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      'Tersedia' => const Color(0xFF198B68),
      'Dipinjam' => _teal,
      'Maintenance' => const Color(0xFFC98F0A),
      _ => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: _teal),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textGrey),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(actionLabel!),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _teal,
                  side: const BorderSide(color: _teal),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
