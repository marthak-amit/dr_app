import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediq/core/router/routes.dart';
import 'package:mediq/core/widgets/widgets.dart';
import 'package:mediq/data/repositories/providers.dart';

import '../widgets/detail_sections.dart';

class DoctorDetailScreen extends ConsumerStatefulWidget {
  const DoctorDetailScreen({super.key, required this.doctorId, this.heroSuffix = ''});
  final String doctorId;
  final String heroSuffix;

  @override
  ConsumerState<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends ConsumerState<DoctorDetailScreen> {
  ConsultType _type = ConsultType.inClinic;
  bool _fav = false;

  String _k(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}k+' : '$n';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = ref.watch(doctorProvider(widget.doctorId)); // sync -> Hero can fly immediately
    final detail = ref.watch(doctorDetailProvider(widget.doctorId));
    final loaded = detail.hasValue;
    final clinic = clinicById(d.clinicId);
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(children: [
        RefreshIndicator(
          edgeOffset: top + 60,
          color: p.primary,
          onRefresh: () async {
            ref.invalidate(doctorDetailProvider(widget.doctorId));
            await ref.read(doctorDetailProvider(widget.doctorId).future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: EdgeInsets.zero,
            children: [
              _hero(context, d, top),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // name block
                  Text(d.name, style: context.tt.headlineMedium).animate().fadeIn(duration: 350.ms).slideY(begin: .05, end: 0),
                  const SizedBox(height: 2),
                  Text(d.specialty, style: context.tt.titleSmall!.copyWith(color: p.primary)),
                  const SizedBox(height: 4),
                  Text(d.qualification, style: context.tt.bodySmall),
                  if (d.registration.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.verified_rounded, size: 16, color: p.success),
                      const SizedBox(width: 6),
                      Expanded(child: Text(d.registration, style: context.tt.labelMedium!.copyWith(color: p.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                  ],
                  const SizedBox(height: 20),
                  // stat bento
                  Row(children: [
                    Expanded(child: StatTile(icon: Icons.groups_rounded, value: _k(d.patients), label: 'Patients', color: p.primary, bg: p.primarySoft)),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(icon: Icons.workspace_premium_rounded, value: '${d.experienceYears} yrs', label: 'Experience', color: p.accent, bg: p.accentSoft)),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(icon: Icons.star_rounded, value: d.rating.toStringAsFixed(1), label: '${fmtCount(d.reviewCount)} reviews', color: p.warning, bg: p.warningSoft)),
                  ]).animate().fadeIn(delay: 80.ms, duration: 350.ms).slideY(begin: .05, end: 0),
                  const SizedBox(height: 24),
                  Text('How would you like to consult?', style: context.tt.titleMedium),
                  const SizedBox(height: 10),
                  ConsultToggle(value: _type, doctor: d, onChanged: (t) => setState(() => _type = t)).animate().fadeIn(delay: 140.ms, duration: 350.ms),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _type == ConsultType.video ? 'Join from home — no travel, link shared 10 min before.' : 'Visit ${clinic.name}. Token-based queue with live tracking.',
                      key: ValueKey(_type),
                      style: context.tt.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 26),
                  if (!loaded) _bodyShimmer(detail.hasError, () => ref.invalidate(doctorDetailProvider(widget.doctorId))) else ..._body(context, d, clinic),
                ]),
              ),
            ],
          ),
        ),
        // glass top buttons
        Positioned(
          left: 16,
          right: 16,
          top: top + 8,
          child: Row(children: [
            _glass(Icons.arrow_back_rounded, () => context.canPop() ? context.pop() : context.go(Routes.home)),
            const Spacer(),
            _glass(_fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, () {
              setState(() => _fav = !_fav);
              showAppSnack(context, _fav ? '${d.name} added to favourites' : 'Removed from favourites', icon: _fav ? Icons.favorite_rounded : Icons.heart_broken_rounded);
            }, color: _fav ? AppColors.accent : Colors.white),
            const SizedBox(width: 10),
            _glass(Icons.ios_share_rounded, () => showAppSnack(context, 'Profile link copied to clipboard', icon: Icons.link_rounded)),
          ]),
        ),
        // sticky bottom bar
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [BoxShadow(color: p.shadow, blurRadius: 24, offset: const Offset(0, -6))],
            ),
            child: Row(children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Consultation fee', style: context.tt.bodySmall),
                AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: Text(rupees(d.feeFor(_type)), key: ValueKey(_type), style: context.tt.headlineSmall)),
              ]),
              const SizedBox(width: 16),
              Expanded(
                child: AppButton(
                  label: 'Book appointment',
                  variant: AppButtonVariant.accent,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push(Routes.book(d.id, type: _type == ConsultType.video ? 'video' : 'clinic')),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _glass(IconData icon, VoidCallback onTap, {Color color = Colors.white}) => TapScale(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: .28), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .3))),
          child: Icon(icon, size: 22, color: color),
        ),
      );

  Widget _hero(BuildContext context, Doctor d, double top) {
    return Container(
      height: 360 + top * .3,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF0A5C64), Color(0xFF0E7C86), Color(0xFF3CC4CF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Stack(alignment: Alignment.bottomCenter, children: [
        Positioned(right: -60, top: 40, child: Container(width: 220, height: 220, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)))),
        Positioned(left: -50, bottom: 40, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .06)))),
        Padding(
          padding: EdgeInsets.only(top: top + 64),
          child: Hero(
            tag: '${d.heroTag}${widget.heroSuffix}',
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(140), bottom: Radius.circular(40)),
              child: SizedBox(
                width: 250,
                height: double.infinity,
                child: Image.asset(d.photo, fit: BoxFit.cover, alignment: Alignment.topCenter, cacheWidth: 800),
              ),
            ),
          ),
        ),
        if (d.availableToday)
          Positioned(
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .95), borderRadius: AppRadius.rPill),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: context.pal.success, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('Available today', style: context.tt.labelMedium!.copyWith(color: AppColors.primaryDark)),
              ]),
            ),
          ),
      ]),
    );
  }

  Widget _bodyShimmer(bool error, VoidCallback retry) {
    if (error) return SizedBox(height: 300, child: ErrorState(onRetry: retry));
    return const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ShimmerBox(width: 90, height: 20),
      SizedBox(height: 12),
      ShimmerBox(height: 14),
      SizedBox(height: 8),
      ShimmerBox(height: 14),
      SizedBox(height: 8),
      ShimmerBox(width: 220, height: 14),
      SizedBox(height: 28),
      ShimmerBox(height: 260, radius: 28),
      SizedBox(height: 24),
      ShimmerBox(height: 120, radius: 24),
    ]);
  }

  List<Widget> _body(BuildContext context, Doctor d, Clinic clinic) {
    final p = context.pal;
    Widget sec(int i, Widget w) => w.animate().fadeIn(delay: (60 * i).ms, duration: 380.ms).slideY(begin: .05, end: 0, delay: (60 * i).ms, duration: 380.ms);
    return [
      sec(0, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('About Dr. ${d.shortName.split(' ').first}', style: context.tt.titleMedium),
        const SizedBox(height: 8),
        ExpandableText(d.about),
      ])),
      if (d.expertise.isNotEmpty) ...[
        const SizedBox(height: 22),
        sec(1, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Expertise', style: context.tt.titleMedium),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final e in d.expertise) StatusChip(label: e, color: p.primary, bg: p.primarySoft, icon: Icons.check_circle_rounded)]),
        ])),
      ],
      if (d.awards.isNotEmpty) ...[
        const SizedBox(height: 22),
        sec(2, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Awards & recognition', style: context.tt.titleMedium),
          const SizedBox(height: 10),
          for (final a in d.awards)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: p.warningSoft, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Icon(Icons.emoji_events_rounded, color: p.warning, size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text(a, style: context.tt.bodyMedium)),
              ]),
            ),
        ])),
      ],
      const SizedBox(height: 22),
      sec(3, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Speaks', style: context.tt.titleMedium),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final l in d.languages) StatusChip(label: l, color: p.accent, bg: p.accentSoft, icon: Icons.translate_rounded)]),
      ])),
      const SizedBox(height: 26),
      sec(4, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Clinic', style: context.tt.titleMedium),
        const SizedBox(height: 12),
        ClinicCard(clinic: clinic),
      ])),
      const SizedBox(height: 26),
      sec(5, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeader(title: 'Patient reviews', action: 'See all', onAction: () => _allReviews(context, d), padding: EdgeInsets.zero),
        const SizedBox(height: 14),
        AppCard(
          radius: 28,
          child: Column(children: [
            RatingSummary(doctor: d),
            Divider(color: p.border, height: 28),
            for (var i = 0; i < d.reviews.length.clamp(0, 2); i++) ...[
              if (i > 0) Divider(color: p.border, height: 1),
              ReviewTile(review: d.reviews[i]),
            ],
            const SizedBox(height: 4),
            AppButton(label: 'See all ${d.reviews.length} reviews', variant: AppButtonVariant.secondary, size: AppButtonSize.medium, onPressed: () => _allReviews(context, d)),
          ]),
        ),
      ])),
    ];
  }

  void _allReviews(BuildContext context, Doctor d) {
    showAppBottomSheet<void>(
      context,
      title: 'Reviews for ${d.name}',
      fullHeight: true,
      builder: (ctx) => Column(children: [
        for (var i = 0; i < d.reviews.length; i++) ...[
          if (i > 0) Divider(color: ctx.pal.border, height: 1),
          ReviewTile(review: d.reviews[i]),
        ],
      ]),
    );
  }
}
