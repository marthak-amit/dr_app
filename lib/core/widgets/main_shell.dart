import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/providers.dart';
import '../router/routes.dart';
import '../utils/formatters.dart';
import '../theme/app_theme.dart';
import 'app_bottom_sheet.dart';
import 'svg_icon.dart';
import 'tap_scale.dart';

class _Tab {
  const _Tab(this.path, this.label, this.icon, this.activeIcon);
  final String path, label;
  final IconData icon, activeIcon;
}

const _patientTabs = [
  _Tab(Routes.home, 'Home', Icons.home_outlined, Icons.home_rounded),
  _Tab(Routes.appointments, 'Visits', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
  _Tab(Routes.records, 'Records', Icons.folder_copy_outlined, Icons.folder_copy_rounded),
  _Tab(Routes.profile, 'Profile', Icons.person_outline_rounded, Icons.person_rounded),
];

const _doctorTabs = [
  _Tab(Routes.drDashboard, 'Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  _Tab(Routes.drQueue, 'Queue', Icons.groups_outlined, Icons.groups_rounded),
  _Tab(Routes.drSchedule, 'Schedule', Icons.event_available_outlined, Icons.event_available_rounded),
  _Tab(Routes.drMore, 'Profile', Icons.person_outline_rounded, Icons.person_rounded),
];

/// Bottom-nav shell for the patient app (Home · Visits · [Quick book] · Records · Profile).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    final idx = _patientTabs.indexWhere((t) => loc.startsWith(t.path)).clamp(0, 3);
    return Scaffold(
      body: child,
      extendBody: true,
      bottomNavigationBar: _NavBar(
        tabs: _patientTabs,
        index: idx,
        fab: true,
        onTap: (i) => context.go(_patientTabs[i].path),
        onFab: () => _showQuickBook(context),
      ),
    );
  }
}

/// Bottom-nav shell for doctor mode.
class DoctorShell extends StatelessWidget {
  const DoctorShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    final idx = _doctorTabs.indexWhere((t) => loc.startsWith(t.path)).clamp(0, 3);
    return Scaffold(
      body: child,
      bottomNavigationBar: _NavBar(tabs: _doctorTabs, index: idx, fab: false, onTap: (i) => context.go(_doctorTabs[i].path)),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tabs, required this.index, required this.onTap, required this.fab, this.onFab});
  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onTap;
  final bool fab;
  final VoidCallback? onFab;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bottom = MediaQuery.of(context).padding.bottom;
    Widget item(int i) {
      final t = tabs[i];
      final sel = i == index;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(i);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 46,
          padding: EdgeInsets.symmetric(horizontal: sel ? 14 : 11),
          decoration: BoxDecoration(color: sel ? p.primary : Colors.transparent, borderRadius: AppRadius.rPill),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(sel ? t.activeIcon : t.icon, size: 22, color: sel ? p.onPrimary : p.textTertiary),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: sel
                  ? Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(t.label, maxLines: 1, style: context.tt.labelMedium!.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700)),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
        ),
      );
    }

    final half = tabs.length ~/ 2;
    final children = <Widget>[
      for (var i = 0; i < tabs.length; i++) ...[
        if (fab && i == half) const SizedBox(width: 56),
        item(i),
      ],
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, 10 + bottom),
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: p.surface.withValues(alpha: p.isDark ? .86 : .92),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: p.border.withValues(alpha: .8)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children),
            ),
          ),
        ),
        if (fab)
          Positioned(
            top: -18,
            child: TapScale(
              onTap: onFab,
              haptic: true,
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  gradient: AppColors.gradientAccent,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.bg, width: 4),
                  boxShadow: [BoxShadow(color: p.accent.withValues(alpha: .5), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.event_available_rounded, color: Colors.white, size: 28),
              ),
            ),
          ),
      ]),
    );
  }
}

void _showQuickBook(BuildContext context) {
  showAppBottomSheet<void>(
    context,
    title: 'Book with Dr. Patel',
    builder: (ctx) {
      final p = ctx.pal;
      Widget tile(String icon, String title, String sub, Color c, Color bg, VoidCallback onTap) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TapScale(
              onTap: () {
                Navigator.pop(ctx);
                onTap();
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: p.surface, borderRadius: AppRadius.rLg, border: Border.all(color: p.border)),
                child: Row(children: [
                  Container(width: 48, height: 48, decoration: BoxDecoration(color: bg, borderRadius: AppRadius.rMd), child: Center(child: SvgIcon(icon, size: 24, color: c))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ctx.tt.titleSmall), Text(sub, style: ctx.tt.bodySmall)])),
                  Icon(Icons.chevron_right_rounded, color: p.textTertiary),
                ]),
              ),
            ),
          );
      final d = practiceDoctor;
      return Column(children: [
        tile('stethoscope', 'In-clinic visit · ${rupees(d.fee)}', 'See ${d.name} at ${practiceClinic.name}', p.primary, p.primarySoft, () => context.push(Routes.book(d.id, type: 'clinic'))),
        tile('video', 'Video consultation · ${rupees(d.videoFee)}', 'Consult ${d.shortName} from home', p.accent, p.accentSoft, () => context.push(Routes.book(d.id, type: 'video'))),
        tile('test-tube-diagonal', 'Lab test at home', 'Free sample pickup, reports in 24 hrs', p.success, p.successSoft, () => context.push(Routes.labTests)),
        tile('house-plus', 'Chat with clinic desk', 'Ask the front desk anything', p.warning, p.warningSoft, () => context.push(Routes.chat)),
      ]);
    },
  );
}
