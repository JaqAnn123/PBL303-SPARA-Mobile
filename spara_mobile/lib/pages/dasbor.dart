import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/facility_model.dart';
import '../models/loan_model.dart';
import '../services/api_client.dart';
import '../services/local_notification_service.dart';
import '../services/notification_center.dart';
import '../services/session.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_pagination.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/facility_image.dart';
import '../widgets/profile_avatar_menu.dart';
import 'bottom_nav_pages.dart';
import 'facility_detail_page.dart';
import 'login.dart';
import 'riwayat.dart';
import 'profil.dart';

class DasborPage extends StatefulWidget {
  const DasborPage({
    super.key,
    this.user,
    this.initialFacilities,
    this.initialLoans,
  });

  final AppUser? user;
  final List<Facility>? initialFacilities;
  final List<LoanRecord>? initialLoans;

  @override
  State<DasborPage> createState() => _DasborPageState();
}

class _DasborPageState extends State<DasborPage> with WidgetsBindingObserver {
  static const int _itemsPerPage = 3;
  static const _pageBackground = AppColors.pageBackground;
  static const _cardBackground = Color(0xFFFFFAF6);
  static const _cardBorder = Color(0xFFF0E2D6);
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const _equipmentTypes = [
    (
      label: 'Proyektor',
      icon: Icons.video_camera_front_outlined,
      keywords: ['proyektor', 'projector'],
    ),
    (
      label: 'Komputer / Laptop',
      icon: Icons.computer_outlined,
      keywords: ['komputer', 'laptop', 'pc', 'notebook'],
    ),
    (
      label: 'Kamera',
      icon: Icons.photo_camera_outlined,
      keywords: ['kamera', 'camera'],
    ),
    (
      label: 'Audio',
      icon: Icons.mic_none_outlined,
      keywords: ['speaker', 'mikrofon', 'microphone', 'audio', 'sound'],
    ),
    (
      label: 'Papan Tulis',
      icon: Icons.draw_outlined,
      keywords: ['papan', 'whiteboard'],
    ),
  ];

  final ValueNotifier<int> _syncVersion = ValueNotifier<int>(0);

  int _navIndex = 0;
  int _currentPage = 1;
  String _recommendationFilter = 'Semua';

  List<Facility> _allFacilities = const [];
  bool _isLoadingFacilities = true;
  String? _facilitiesError;

  List<LoanRecord> _loans = const [];
  bool _isLoadingLoans = true;
  String? _loansError;

  AppUser? _user;
  String _lastNotifSignature = '';
  bool _handlingUnauthorized = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user ?? Session.instance.user;
    if (widget.initialFacilities != null) {
      _allFacilities = widget.initialFacilities!;
      _isLoadingFacilities = false;
    }
    if (widget.initialLoans != null) {
      _loans = widget.initialLoans!;
      _isLoadingLoans = false;
    }
    WidgetsBinding.instance.addObserver(this);
    NotificationCenter.instance.addListener(_onNotificationsChanged);
    LocalNotificationService.instance.onNotificationTap = (_) {
      if (mounted) _showNotifications();
    };
    NotificationCenter.instance.start();
    _loadDashboardData(
      silent: widget.initialFacilities != null && widget.initialLoans != null,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationCenter.instance.removeListener(_onNotificationsChanged);
    LocalNotificationService.instance.onNotificationTap = null;
    NotificationCenter.instance.stop();
    _syncVersion.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _loadDashboardData(silent: true);
      _syncVersion.value++;
    }
  }

  void _onNotificationsChanged() {
    if (!mounted) return;
    final signature = NotificationCenter.instance.items
        .map((n) => '${n.id}:${n.type}:${n.isRead}')
        .join('|');
    if (_lastNotifSignature.isNotEmpty && signature != _lastNotifSignature) {
      _loadDashboardData(silent: true);
      _syncVersion.value++;
    }
    _lastNotifSignature = signature;
    setState(() {});
  }

  Future<void> _loadDashboardData({bool silent = false}) async {
    await Future.wait([
      _loadFacilities(silent: silent),
      _loadLoans(silent: silent),
      _refreshUser(),
    ]);
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      _loadDashboardData(silent: true),
      NotificationCenter.instance.refresh(announceNew: false),
    ]);
    _syncVersion.value++;
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingUnauthorized || !mounted) return;
    _handlingUnauthorized = true;
    NotificationCenter.instance.stop();
    await Session.instance.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> _refreshUser() async {
    if (!Session.instance.isLoggedIn) return;
    try {
      final user = await SparaApi.instance.me();
      await Session.instance.updateUser(user);
      if (!mounted) return;
      setState(() => _user = user);
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _handleUnauthorized();
    } catch (_) {
      //
    }
  }

  Future<void> _loadFacilities({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoadingFacilities = true;
        _facilitiesError = null;
      });
    }
    try {
      final facilities = await SparaApi.instance.getFacilities();
      if (!mounted) return;
      setState(() {
        _allFacilities = facilities;
        _isLoadingFacilities = false;
        _facilitiesError = null;
      });
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() {
        if (!silent || _allFacilities.isEmpty) _facilitiesError = e.message;
        _isLoadingFacilities = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (!silent || _allFacilities.isEmpty) {
          _facilitiesError = 'Gagal memuat data fasilitas.';
        }
        _isLoadingFacilities = false;
      });
    }
  }

  Future<void> _loadLoans({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoadingLoans = true;
        _loansError = null;
      });
    }
    try {
      final loans = await SparaApi.instance.getRiwayat();
      if (!mounted) return;
      setState(() {
        _loans = loans;
        _isLoadingLoans = false;
        _loansError = null;
      });
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() {
        if (!silent || _loans.isEmpty) _loansError = e.message;
        _isLoadingLoans = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (!silent || _loans.isEmpty) {
          _loansError = 'Gagal memuat data peminjaman.';
        }
        _isLoadingLoans = false;
      });
    }
  }

  void _onChildLoanChanged() {
    _loadDashboardData(silent: true);
    NotificationCenter.instance.refresh(announceNew: false);
  }

  bool _matchesEquipment(
    Facility f,
    ({String label, IconData icon, List<String> keywords}) type,
  ) {
    final n = f.name.toLowerCase();
    return type.keywords.any(n.contains);
  }

  String _equipmentLabelFor(Facility f) {
    for (final t in _equipmentTypes) {
      if (_matchesEquipment(f, t)) return t.label;
    }
    return 'Lainnya';
  }

  List<String> _tagsFor(Facility f) =>
      f.type == 'Ruangan' ? f.facilities : <String>[_equipmentLabelFor(f)];

  List<Facility> get _filteredFacilities => _allFacilities.where((f) {
    if (f.status != 'Tersedia') return false;
    if (_recommendationFilter == 'Ruangan') return f.type == 'Ruangan';
    if (_recommendationFilter == 'Alat') return f.type != 'Ruangan';
    return true;
  }).toList();

  int get _inProgressCount => _loans.where((l) => l.isPending).length;

  int get _completedThisYearCount {
    final currentYear = DateTime.now().year;
    return _loans
        .where((l) => l.isApproved && l.scheduledAt.year == currentYear)
        .length;
  }

  List<LoanRecord> get _recentLoans => _loans.take(3).toList();

  int _pageCountFor(int total) =>
      (total / _itemsPerPage).ceil().clamp(1, 999).toInt();

  AppUser? get _currentUser => Session.instance.user ?? _user;

  String get _displayName {
    final name = _currentUser?.name.trim() ?? '';
    return name.isEmpty ? 'Pengguna SPARA' : name;
  }

  void _onNavTap(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    final changed = index != _navIndex;
    setState(() => _navIndex = index);
    if (!changed) return;
    if (index == 0) {
      _loadDashboardData(silent: true);
    } else if (index == 1 || index == 2) {
      _syncVersion.value++;
    } else if (index == 3) {
      _refreshUser();
    }
  }

  void _goToPage(int page, int pageCount) {
    if (page < 1 || page > pageCount) return;
    setState(() => _currentPage = page);
  }

  void _toast(
    String message, {
    bool isSuccess = false,
    bool isError = false,
    IconData icon = Icons.info_outline_rounded,
  }) {
    if (isError) {
      AppFeedback.showError(context, message);
    } else if (isSuccess) {
      AppFeedback.showSuccess(context, message);
    } else {
      AppFeedback.showInfo(context, message, icon: icon);
    }
  }

  Future<void> _showNotifications() async {
    final center = NotificationCenter.instance;
    center.refresh();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: ListenableBuilder(
            listenable: center,
            builder: (context, _) {
              final items = center.items;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Notifikasi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      if (center.hasUnread)
                        TextButton(
                          key: const ValueKey('notifications-mark-all-read'),
                          onPressed: center.markAllRead,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.darkTeal,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text(
                            'Tandai semua dibaca',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (center.isLoading && items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      ),
                    )
                  else if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          center.error ?? 'Belum ada notifikasi.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                            height: 1.4,
                          ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.52,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) =>
                            _buildNotificationItem(center, items[index]),
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _onNavTap(2);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkTeal,
                        side: const BorderSide(color: AppColors.darkTeal),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Lihat riwayat peminjaman'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(
    NotificationCenter center,
    AppNotification notification,
  ) {
    final style = _notificationStyle(notification.type);
    return Material(
      key: ValueKey('notification-item-${notification.id}'),
      color: notification.isRead ? Colors.white : style.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => center.markRead(notification.id),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: notification.isRead
                  ? const Color(0xFFE8ECEB)
                  : style.color.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: style.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: style.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!notification.isRead) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 6, right: 6),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: style.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            notification.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.plainMessage,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textGrey,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.timeAgo,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({IconData icon, Color color, Color background}) _notificationStyle(
    String type,
  ) {
    switch (type.toLowerCase()) {
      case 'approved':
      case 'disetujui':
        return (
          icon: AppIcons.statusApproved,
          color: const Color(0xFF2E7D32),
          background: const Color(0xFFEAF7EC),
        );
      case 'progress':
        return (
          icon: Icons.autorenew,
          color: const Color(0xFFB26A00),
          background: const Color(0xFFFFF6E5),
        );
      case 'rejected':
      case 'ditolak':
        return (
          icon: AppIcons.statusRejected,
          color: const Color(0xFFB3261E),
          background: const Color(0xFFFDECEA),
        );
      case 'cancelled':
      case 'dibatalkan':
        return (
          icon: AppIcons.statusCancelled,
          color: const Color(0xFFB26A00),
          background: const Color(0xFFFFF6E5),
        );
      default:
        return (
          icon: AppIcons.statusPending,
          color: const Color(0xFF5F6B69),
          background: const Color(0xFFF1F4F3),
        );
    }
  }

  Future<void> _showFacilityDetail(Facility f) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FacilityDetailPage(facility: f),
      ),
    );
    if (created == true && mounted) {
      setState(() => _navIndex = 0);
      await _refreshAll();
      if (!mounted) return;
      _toast(
        'Pengajuan ${f.name} berhasil dikirim.',
        isSuccess: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _navIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) setState(() => _navIndex = 0);
      },
      child: Scaffold(
        backgroundColor: _pageBackground,
        body: IndexedStack(
          index: _navIndex,
          children: [
            _buildDashboard(context),
            FacilitySearchPage(
              onFacilitySelected: _showFacilityDetail,
              refreshSignal: _syncVersion,
              onOpenProfile: () => _onNavTap(3),
            ),
            LoanHistoryPage(
              refreshSignal: _syncVersion,
              onLoanChanged: _onChildLoanChanged,
              onOpenProfile: () => _onNavTap(3),
            ),
            const ProfilePage(),
          ],
        ),
        bottomNavigationBar: MainBottomNavBar(
          currentIndex: _navIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: _pageBackground,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: RefreshIndicator(
                color: AppColors.darkTeal,
                onRefresh: _refreshAll,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                        child: _buildLoanInfoCard(),
                      ),
                    ),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildRecommendationSection(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final unread = NotificationCenter.instance.unreadCount;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
        child: Row(
          children: [
            ProfileAvatarMenu(
              user: _currentUser,
              size: 44,
              borderColor: Colors.white,
              onOpenProfile: () => _onNavTap(3),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat datang,',
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                  Text(
                    _displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Badge(
              key: const ValueKey('dashboard-notification-badge'),
              isLabelVisible: unread > 0,
              label: unread > 0 ? Text('$unread') : null,
              smallSize: 16,
              backgroundColor: const Color(0xFFFF5252),
              textColor: Colors.white,
              alignment: const AlignmentDirectional(22, 9),
              child: IconButton(
                key: const ValueKey('dashboard-notifications'),
                tooltip: 'Notifikasi',
                onPressed: _showNotifications,
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.darkTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: AppColors.darkTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Informasi Peminjaman Saya',
                  style: TextStyle(
                    color: AppColors.darkTeal,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatBox(
                    key: const ValueKey('stat-in-progress'),
                    icon: AppIcons.statusPending,
                    title: 'Dalam Proses',
                    value: _isLoadingLoans && _loans.isEmpty
                        ? '…'
                        : '$_inProgressCount',
                    unit: 'Pengajuan',
                    caption: 'Sedang menunggu persetujuan pihak kampus',
                    backgroundColor: const Color(0xFFE6F6F3),
                    foregroundColor: AppColors.darkTeal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatBox(
                    key: const ValueKey('stat-completed'),
                    icon: AppIcons.statusCompleted,
                    title: 'Peminjaman Selesai',
                    value: _isLoadingLoans && _loans.isEmpty
                        ? '…'
                        : '$_completedThisYearCount',
                    unit: 'Peminjaman',
                    caption: 'Terhitung pada tahun ini',
                    backgroundColor: const Color(0xFFEEF1FB),
                    foregroundColor: const Color(0xFF26334F),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildRecentActivity(),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('dashboard-view-history'),
              onPressed: () => _onNavTap(2),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: const Text('Lihat Riwayat Lengkap'),
              iconAlignment: IconAlignment.end,
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFE6F6F3),
                foregroundColor: AppColors.darkTeal,
                side: BorderSide(
                  color: AppColors.accentTeal.withValues(alpha: 0.35),
                ),
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    Key? key,
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required String caption,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return Material(
      key: key,
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _onNavTap(2),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: foregroundColor.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: foregroundColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: foregroundColor, size: 18),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 30,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        unit,
                        style: TextStyle(
                          color: foregroundColor.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                caption,
                style: TextStyle(
                  color: foregroundColor.withValues(alpha: 0.72),
                  fontSize: 10.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmtShortDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  String _fmtSubmittedDate(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return 'Diajukan pada ${_fmtShortDate(d)}, $hh:$mm';
  }

  Widget _buildRecentActivity() {
    final recent = _recentLoans;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDEEE8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3C9BC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.history_rounded,
                color: Color(0xFFB3472F),
                size: 17,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Aktivitas Terbaru',
                  style: TextStyle(
                    color: Color(0xFFB3472F),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Beberapa aktivitas peminjaman kamu baru-baru ini.',
            style: TextStyle(color: AppColors.textGrey, fontSize: 11),
          ),
          const SizedBox(height: 10),
          if (_isLoadingLoans && _loans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.darkTeal,
                  ),
                ),
              ),
            )
          else if (_loansError != null && _loans.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _loansError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: _loadLoans,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Muat ulang'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.darkTeal,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
            )
          else if (recent.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Belum ada aktivitas peminjaman. Ajukan sarana dari Rekomendasi Kilat di bawah.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textGrey,
                  height: 1.4,
                ),
              ),
            )
          else
            for (var i = 0; i < recent.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _buildActivityItem(recent[i]),
            ],
        ],
      ),
    );
  }

  ({Color bg, Color fg}) _statusColors(LoanStatus status) {
    switch (status) {
      case LoanStatus.approved:
        return (bg: const Color(0xFFDDF3E1), fg: const Color(0xFF2E7D32));
      case LoanStatus.rejected:
        return (bg: const Color(0xFFFBDADA), fg: const Color(0xFFB3261E));
      case LoanStatus.cancelled:
        return (bg: const Color(0xFFEAECEF), fg: const Color(0xFF5F6B69));
      case LoanStatus.pending:
        return (bg: const Color(0xFFFFEFC7), fg: const Color(0xFFB26A00));
    }
  }

  Widget _buildActivityItem(LoanRecord loan) {
    final c = _statusColors(loan.status);
    final isEquipment = loan.isEquipment;
    final facilityIcon = AppIcons.forLoan(isEquipment: isEquipment);
    final iconColor = isEquipment
        ? const Color(0xFFB26A00)
        : AppColors.darkTeal;
    final iconBg = isEquipment
        ? const Color(0xFFFFF4E5)
        : const Color(0xFFE6F6F3);

    return Material(
      key: ValueKey('dashboard-activity-${loan.code}'),
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showActivityDetail(loan),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF2DFD6)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(facilityIcon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            '#${loan.code}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGrey,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.bg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.forLoanStatus(loan.status),
                                  size: 12,
                                  color: c.fg,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    loan.status.dashboardLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.fg,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      loan.facilityName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loan.activityName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _fmtSubmittedDate(loan.submittedAt),
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showActivityDetail(LoanRecord loan) async {
    final c = _statusColors(loan.status);
    final dateText = loan.endDate != null && loan.endDate != loan.scheduledAt
        ? '${_fmtShortDate(loan.scheduledAt)} – ${_fmtShortDate(loan.endDate!)}'
        : _fmtShortDate(loan.scheduledAt);

    Widget detailRow(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '#${loan.code}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.forLoanStatus(loan.status),
                          size: 13,
                          color: c.fg,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            loan.status.dashboardLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.fg,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: loan.isEquipment
                          ? const Color(0xFFFFF4E5)
                          : const Color(0xFFE6F6F3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AppIcons.forLoan(isEquipment: loan.isEquipment),
                      size: 18,
                      color: loan.isEquipment
                          ? const Color(0xFFB26A00)
                          : AppColors.darkTeal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loan.facilityName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F9F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    detailRow('Kegiatan', loan.activityName),
                    detailRow('Jenis', loan.activityTypeLabel),
                    detailRow('Jadwal', '$dateText · ${loan.timeSlot}'),
                    detailRow('PIC', loan.picName),
                    if (loan.notes != null) detailRow('Keterangan', loan.notes!),
                    if (loan.headReason != null)
                      detailRow('Catatan', loan.headReason!),
                  ],
                ),
              ),
              if (loan.approvals.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Alur Persetujuan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                for (final step in loan.approvals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          AppIcons.forLoanStatus(step.status),
                          size: 16,
                          color: _statusColors(step.status).fg,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step.approverName ?? step.roleLabel,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        Text(
                          step.status.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _statusColors(step.status).fg,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  if (loan.isPending && loan.dbId > 0) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        key: ValueKey('dashboard-cancel-${loan.code}'),
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _cancelLoanFromDashboard(loan);
                        },
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Batalkan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFB3261E),
                          side: const BorderSide(color: Color(0xFFB3261E)),
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _onNavTap(2);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkTeal,
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Lihat di Riwayat'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelLoanFromDashboard(LoanRecord loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.error_outline, color: Colors.red, size: 36),
        title: const Text('Batalkan pengajuan?'),
        content: Text(
          'Peminjaman ${loan.facilityName} akan dibatalkan dan tidak dapat '
          'dikembalikan.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await SparaApi.instance.cancelPeminjaman(loan.dbId);
      if (!mounted) return;
      await _refreshAll();
      if (!mounted) return;
      _toast(
        'Pengajuan ${loan.code} dibatalkan.',
        isSuccess: true,
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _handleUnauthorized();
        return;
      }
      if (!mounted) return;
      _toast(
        'Gagal membatalkan pengajuan: ${e.message}',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _toast(
        'Gagal membatalkan pengajuan karena kendala koneksi atau server. Coba lagi nanti.',
        isError: true,
      );
    }
  }

  Widget _buildRecommendationSection() {
    final filtered = _filteredFacilities;
    final pageCount = _pageCountFor(filtered.length);
    final page = _currentPage.clamp(1, pageCount).toInt();
    final items = filtered
        .skip((page - 1) * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();

    return Container(
      key: const ValueKey('recommendation-panel'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF104D47), Color(0xFF176B63)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFFFFC107),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rekomendasi Kilat',
                      style: TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Saran alat dan ruangan yang tersedia.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFD1F0EB),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildRecommendationSwitch(),
          const SizedBox(height: 16),
          if (_isLoadingFacilities)
            _buildFacilitiesLoading()
          else if (_facilitiesError != null)
            _buildFacilitiesError()
          else if (items.isEmpty)
            _buildEmptyRecommendation()
          else
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Column(
                key: ValueKey('page-$_recommendationFilter-$page'),
                children: [
                  for (final f in items)
                    _FacilityCard(
                      facility: f,
                      tags: _tagsFor(f),
                      onDetail: () => _showFacilityDetail(f),
                      onBorrow: () => _showFacilityDetail(f),
                    ),
                ],
              ),
            ),
          if (!_isLoadingFacilities &&
              _facilitiesError == null &&
              filtered.isNotEmpty)
            AppPagination(
              currentPage: page,
              pageCount: pageCount,
              totalItems: filtered.length,
              itemLabel: 'fasilitas',
              keyPrefix: 'recommendation',
              onDark: true,
              onPageChanged: (nextPage) => _goToPage(nextPage, pageCount),
            ),
        ],
      ),
    );
  }

  Widget _buildRecommendationSwitch() {
    const options = [
      (key: 'Ruangan', label: 'Ruangan', icon: AppIcons.room),
      (key: 'Alat', label: 'Alat', icon: AppIcons.equipment),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final opt in options)
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey('recommendation-filter-${opt.key.toLowerCase()}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _recommendationFilter =
                          _recommendationFilter == opt.key ? 'Semua' : opt.key;
                      _currentPage = 1;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _recommendationFilter == opt.key
                          ? const Color(0xFF0A433E)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          opt.icon,
                          size: 16,
                          color: _recommendationFilter == opt.key
                              ? Colors.white
                              : const Color(0xFF1D4642),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            opt.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: _recommendationFilter == opt.key
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                              color: _recommendationFilter == opt.key
                                  ? Colors.white
                                  : const Color(0xFF1D4642),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFacilitiesLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Memuat data fasilitas...',
              style: TextStyle(color: Color(0xFFD1F0EB), fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateMessage({
    required IconData icon,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFD1F0EB), size: 44),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFD1F0EB), fontSize: 12.5),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(actionLabel),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  minimumSize: const Size(0, 42),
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

  Widget _buildFacilitiesError() => _buildStateMessage(
    icon: Icons.cloud_off,
    title: 'Gagal memuat data',
    message: _facilitiesError ?? 'Periksa koneksi ke server.',
    actionLabel: 'Coba lagi',
    onAction: _loadFacilities,
  );

  Widget _buildEmptyRecommendation() => _buildStateMessage(
    icon: Icons.search_off,
    title: 'Belum ada rekomendasi',
    message: 'Fasilitas yang tersedia akan muncul di sini.',
  );
}


class _FacilityCard extends StatelessWidget {
  const _FacilityCard({
    required this.facility,
    required this.tags,
    required this.onDetail,
    required this.onBorrow,
  });

  final Facility facility;
  final List<String> tags;
  final VoidCallback onDetail;
  final VoidCallback onBorrow;

  static const Color _lihatDetailColor = Color(0xFF152B30);
  static const Color _pinjamColor = Color(0xFF169859);

  bool get _isRoom => facility.type == 'Ruangan';

  String get _capacityLabel {
    final m = RegExp(r'\d+').firstMatch(facility.capacity);
    if (_isRoom && m != null) return 'Maks. ${m.group(0)} Orang';
    return facility.capacity.trim();
  }

  @override
  Widget build(BuildContext context) {
    final chips = <String>[
      if (_capacityLabel.isNotEmpty) _capacityLabel,
      ...tags,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onDetail,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FacilityImage(
                      facility: facility,
                      fit: BoxFit.cover,
                      iconSize: 52,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.14),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.24),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.forFacilityType(facility.type),
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            facility.type,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            AppIcons.building,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            facility.building,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        facility.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F3EC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        facility.id,
                        style: const TextStyle(
                          color: _pinjamColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildLimitedChips(context, chips),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: ValueKey('detail-${facility.id}'),
                        onPressed: onDetail,
                        icon: const Icon(Icons.info, size: 16),
                        label: const Text('Lihat Detail'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _lihatDetailColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: ValueKey('borrow-${facility.id}'),
                        onPressed: onBorrow,
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        iconAlignment: IconAlignment.end,
                        label: const Text('Pinjam Sekarang'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _pinjamColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitedChips(BuildContext context, List<String> chips) {
    final maxWidth = (MediaQuery.sizeOf(context).width - 60).clamp(
      120.0,
      1200.0,
    );
    const spacing = 6.0;
    const maxRows = 2;
    final textScaler = MediaQuery.textScalerOf(context);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final baseStyle = defaultStyle.merge(
      const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    );
    final moreStyle = defaultStyle.merge(
      const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
    );

    double measureChipWidth(String label, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        maxLines: 1,
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();
      final width = painter.width + 20.5;
      return width > maxWidth ? maxWidth : width;
    }

    bool fitsInTwoRows(List<double> widths) {
      var rows = 1;
      var rowWidth = 0.0;
      for (final w in widths) {
        if (rowWidth == 0) {
          rowWidth = w;
        } else if (rowWidth + spacing + w <= maxWidth) {
          rowWidth += spacing + w;
        } else {
          rows++;
          if (rows > maxRows) return false;
          rowWidth = w;
        }
      }
      return true;
    }

    final chipWidths = [
      for (final chip in chips) measureChipWidth(chip, baseStyle),
    ];

    if (fitsInTwoRows(chipWidths)) {
      return Wrap(
        spacing: spacing,
        runSpacing: 6,
        children: [for (final c in chips) _infoChip(c)],
      );
    }

    var visibleCount = 1;
    for (var k = chips.length - 1; k >= 1; k--) {
      final remaining = chips.length - k;
      final moreWidth = measureChipWidth('+$remaining', moreStyle) + 2;
      if (fitsInTwoRows([...chipWidths.take(k), moreWidth])) {
        visibleCount = k;
        break;
      }
    }

    final remaining = chips.length - visibleCount;
    return Wrap(
      spacing: spacing,
      runSpacing: 6,
      children: [
        for (final c in chips.take(visibleCount)) _infoChip(c),
        _moreChip(remaining),
      ],
    );
  }

  Widget _moreChip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F3EC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB7DEC9)),
      ),
      child: Text(
        '+$count',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F6B43),
        ),
      ),
    );
  }

  Widget _infoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF3F4A52),
        ),
      ),
    );
  }
}