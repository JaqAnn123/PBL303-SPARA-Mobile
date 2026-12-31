import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppPagination extends StatelessWidget {
  const AppPagination({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.totalItems,
    required this.itemLabel,
    required this.onPageChanged,
    this.keyPrefix = 'pagination',
    this.dockedBottom = false,
    this.onDark = false,
  });

  final int currentPage;
  final int pageCount;
  final int totalItems;
  final String itemLabel;
  final ValueChanged<int> onPageChanged;
  final String keyPrefix;
  final bool dockedBottom;
  final bool onDark;

  static const Color _activeColor = Color(0xFF064B45);
  static const Color _borderColor = Color(0xFFD7E3E0);
  static const Color _disabledBg = Color(0xFFE3E8E6);

  List<int> _pageTokens(int page, int count) {
    if (count <= 5) return List.generate(count, (i) => i + 1);
    final set = <int>{1, count, page - 1, page, page + 1}
      ..removeWhere((p) => p < 1 || p > count);
    final sorted = set.toList()..sort();
    final out = <int>[];
    for (var i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) out.add(-1);
      out.add(sorted[i]);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final safePageCount = pageCount < 1 ? 1 : pageCount;
    final page = currentPage.clamp(1, safePageCount).toInt();
    final tokens = _pageTokens(page, safePageCount);

    Widget arrowButton({
      required Key key,
      required String tooltip,
      required IconData icon,
      required VoidCallback? onTap,
    }) {
      final enabled = onTap != null;
      return Tooltip(
        message: tooltip,
        child: Material(
          color: enabled
              ? (onDark ? Colors.white : _activeColor)
              : (onDark ? Colors.white.withValues(alpha: 0.14) : _disabledBg),
          shape: const CircleBorder(),
          child: InkWell(
            key: key,
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 24,
                color: enabled
                    ? (onDark ? _activeColor : Colors.white)
                    : (onDark ? Colors.white38 : Colors.grey.shade500),
              ),
            ),
          ),
        ),
      );
    }

    final content = SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          dockedBottom ? 10 : 4,
          16,
          dockedBottom ? 10 : 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (safePageCount > 1) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    arrowButton(
                      key: ValueKey('$keyPrefix-previous'),
                      tooltip: 'Sebelumnya',
                      icon: Icons.chevron_left_rounded,
                      onTap: page > 1 ? () => onPageChanged(page - 1) : null,
                    ),
                    const SizedBox(width: 8),
                    for (final t in tokens)
                      if (t == -1)
                        SizedBox(
                          width: 24,
                          child: Center(
                            child: Text(
                              '…',
                              style: TextStyle(
                                color: onDark
                                    ? const Color(0xFFD1F0EB)
                                    : AppColors.textGrey,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else
                        Semantics(
                          button: true,
                          selected: t == page,
                          label: 'Halaman $t',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: t == page
                                    ? null
                                    : () => onPageChanged(t),
                                child: AnimatedContainer(
                                  key: ValueKey('$keyPrefix-page-$t'),
                                  duration: const Duration(milliseconds: 200),
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: t == page
                                        ? (onDark ? Colors.white : _activeColor)
                                        : (onDark
                                              ? Colors.white.withValues(
                                                  alpha: 0.14,
                                                )
                                              : Colors.white),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: t == page
                                          ? (onDark
                                                ? Colors.white
                                                : _activeColor)
                                          : (onDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.28,
                                                  )
                                                : _borderColor),
                                    ),
                                  ),
                                  child: Text(
                                    '$t',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: t == page
                                          ? (onDark
                                                ? _activeColor
                                                : Colors.white)
                                          : (onDark
                                                ? Colors.white
                                                : _activeColor),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    const SizedBox(width: 8),
                    arrowButton(
                      key: ValueKey('$keyPrefix-next'),
                      tooltip: 'Berikutnya',
                      icon: Icons.chevron_right_rounded,
                      onTap: page < safePageCount
                          ? () => onPageChanged(page + 1)
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              'Halaman $page dari $safePageCount  ·  $totalItems $itemLabel',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: onDark ? const Color(0xFFD1F0EB) : AppColors.textGrey,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    if (!dockedBottom) return content;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE7DFD1))),
      ),
      child: SafeArea(top: false, child: content),
    );
  }
}
