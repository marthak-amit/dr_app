import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediq/core/router/routes.dart';
import 'package:mediq/core/widgets/widgets.dart';
import 'package:mediq/data/repositories/providers.dart';
import 'package:mediq/features/doctor_detail/presentation/widgets/map_snapshot.dart';

/// Hero card for "your doctor" – the single doctor of this practice.
class DoctorHeroCard extends StatelessWidget {
  const DoctorHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final d = practiceDoctor;
    return TapScale(
      scale: .985,
      onTap: () => context.push(Routes.doctor(d.id, heroSuffix: 'home')),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF0A5C64), Color(0xFF0E7C86), Color(0xFF22B3BD)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: .32), blurRadius: 28, offset: const Offset(0, 14))],
        ),
        child: Stack(children: [
          Positioned(right: -50, top: -60, child: _blob(190, .08)),
          Positioned(left: -40, bottom: -70, child: _blob(150, .06)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _glass(context, [
                      Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF5EEAC0), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Flexible(child: Text(d.availableToday ? 'Available today' : d.nextAvailable, style: context.tt.labelSmall!.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 14),
                    Text('Your doctor', style: context.tt.labelMedium!.copyWith(color: Colors.white70)),
                    const SizedBox(height: 2),
                    Text(d.name, style: context.tt.headlineSmall!.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.15), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${d.specialty} · ${d.experienceYears} yrs', style: context.tt.bodySmall!.copyWith(color: Colors.white.withValues(alpha: .85)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.star_rounded, size: 18, color: AppColors.star),
                      const SizedBox(width: 4),
                      Flexible(child: Text('${d.rating.toStringAsFixed(1)}  ·  ${fmtCount(d.reviewCount)} reviews', style: context.tt.labelMedium!.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                  ]),
                ),
                const SizedBox(width: 12),
                Hero(
                  tag: '${d.heroTag}home',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 112,
                      height: 138,
                      color: Colors.white.withValues(alpha: .15),
                      child: Image.asset(d.photo, fit: BoxFit.cover, alignment: Alignment.topCenter, cacheWidth: 400),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _heroBtn(context, 'Book visit', Icons.event_available_rounded, true, () => context.push(Routes.book(d.id, type: 'clinic')))),
                const SizedBox(width: 10),
                Expanded(child: _heroBtn(context, 'Video consult', Icons.videocam_rounded, false, () => context.push(Routes.book(d.id, type: 'video')))),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _blob(double s, double a) => Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: a)));

  Widget _glass(BuildContext context, List<Widget> kids) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: AppRadius.rPill),
        child: Row(mainAxisSize: MainAxisSize.min, children: kids),
      );

  Widget _heroBtn(BuildContext context, String label, IconData icon, bool filled, VoidCallback onTap) => TapScale(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: filled ? Colors.white : Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(16),
            border: filled ? null : Border.all(color: Colors.white.withValues(alpha: .35)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: filled ? AppColors.primaryDark : Colors.white),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: context.tt.labelLarge!.copyWith(color: filled ? AppColors.primaryDark : Colors.white, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ]),
        ),
      );
}

/// Bento grid of everything a patient can do with their doctor.
class CareBento extends ConsumerWidget {
  const CareBento({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.pal;
    final d = practiceDoctor;
    final reminders = ref.watch(remindersProvider).valueOrNull ?? const <MedicineReminder>[];
    final taken = reminders.where((r) => r.taken).length;
    final vitals = (ref.watch(vitalsProvider).valueOrNull ?? const <VitalEntry>[]).where((v) => v.type == VitalType.bp).toList()..sort((a, b) => a.date.compareTo(b.date));
    final bp = vitals.isEmpty ? null : vitals.last;
    final bpText = bp == null ? 'Track BP & sugar' : '${bp.value.round()}/${bp.value2?.round() ?? '-'} mmHg';
    const gap = 12.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(children: [
        Row(children: [
          Expanded(child: _Big(icon: Icons.local_hospital_rounded, title: 'In-clinic visit', price: rupees(d.fee), note: 'Skip the queue with a token', color: AppColors.primary, onTap: () => context.push(Routes.book(d.id, type: 'clinic')))),
          const SizedBox(width: gap),
          Expanded(child: _Big(icon: Icons.videocam_rounded, title: 'Video consult', price: rupees(d.videoFee), note: 'From the comfort of home', color: AppColors.accent, onTap: () => context.push(Routes.book(d.id, type: 'video')))),
        ]),
        const SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: _Tile(
                tall: true,
                icon: Icons.alarm_rounded,
                color: p.warning,
                bg: p.warningSoft,
                title: 'Reminders',
                subtitle: reminders.isEmpty ? 'Never miss a dose' : '$taken of ${reminders.length} taken today',
                progress: reminders.isEmpty ? null : taken / reminders.length,
                onTap: () => context.push(Routes.reminders),
              ),
            ),
            const SizedBox(width: gap),
            Expanded(
              child: Column(children: [
                _Tile(icon: Icons.medication_rounded, color: p.primary, bg: p.primarySoft, title: 'Prescriptions', subtitle: 'Digital Rx', compact: true, onTap: () => context.push(Routes.prescriptions)),
                const SizedBox(height: gap),
                _Tile(icon: Icons.science_rounded, color: p.accent, bg: p.accentSoft, title: 'Lab tests', subtitle: 'Home sample', compact: true, onTap: () => context.push(Routes.labTests)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: gap),
        Row(children: [
          Expanded(child: _Tile(icon: Icons.monitor_heart_rounded, color: p.danger, bg: p.dangerSoft, title: 'Vitals', subtitle: bpText, onTap: () => context.push(Routes.vitals))),
          const SizedBox(width: gap),
          Expanded(child: _Tile(icon: Icons.folder_copy_rounded, color: p.success, bg: p.successSoft, title: 'Records', subtitle: 'Reports & scans', onTap: () => context.go(Routes.records))),
        ]),
        const SizedBox(height: gap),
        _Tile(icon: Icons.chat_bubble_rounded, color: p.primary, bg: p.primarySoft, title: 'Message the clinic desk', subtitle: 'Replies in a few minutes', compact: true, wide: true, onTap: () => context.push(Routes.chat)),
      ]),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({required this.icon, required this.title, required this.price, required this.note, required this.color, required this.onTap});
  final IconData icon;
  final String title, price, note;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return TapScale(
      onTap: onTap,
      scale: .97,
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: p.border.withValues(alpha: .7)),
          boxShadow: p.isDark ? null : [BoxShadow(color: p.shadow, blurRadius: 22, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 22)),
            const Spacer(),
            Container(width: 30, height: 30, decoration: BoxDecoration(color: p.surfaceAlt, shape: BoxShape.circle), child: Icon(Icons.arrow_outward_rounded, size: 16, color: p.textSecondary)),
          ]),
          const Spacer(),
          Text(title, style: context.tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(price, style: context.tt.headlineSmall!.copyWith(color: color, fontWeight: FontWeight.w800)),
          Text(note, style: context.tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.bg, required this.title, required this.subtitle, required this.onTap, this.compact = false, this.tall = false, this.wide = false, this.progress});
  final IconData icon;
  final Color color, bg;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool compact, tall, wide;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final iconBox = Container(width: 40, height: 40, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 21));
    final texts = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(title, style: context.tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      Text(subtitle, style: context.tt.bodySmall, maxLines: tall ? 2 : 1, overflow: TextOverflow.ellipsis),
    ]);
    final Widget body;
    if (compact) {
      body = Row(children: [iconBox, const SizedBox(width: 12), Expanded(child: texts), if (wide) Icon(Icons.chevron_right_rounded, color: p.textTertiary)]);
    } else if (tall) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Stack(alignment: Alignment.center, children: [
          SizedBox(
            width: 64,
            height: 64,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress ?? 0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => CircularProgressIndicator(value: v, strokeWidth: 6, strokeCap: StrokeCap.round, backgroundColor: bg, valueColor: AlwaysStoppedAnimation(color)),
            ),
          ),
          Icon(icon, color: color, size: 24),
        ]),
        const SizedBox(height: 12),
        texts,
      ]);
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [iconBox, const SizedBox(height: 14), texts]);
    }
    return TapScale(
      onTap: onTap,
      scale: .97,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 12 : 16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: p.border.withValues(alpha: .7)),
          boxShadow: p.isDark ? null : [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: body,
      ),
    );
  }
}

/// "Today at the clinic": hours, live queue snapshot, map and contact actions.
class ClinicTodayCard extends ConsumerWidget {
  const ClinicTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.pal;
    final c = practiceClinic;
    final q = ref.watch(queueProvider);
    final waiting = q.waiting.length;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.border.withValues(alpha: .7)),
        boxShadow: p.isDark ? null : [BoxShadow(color: p.shadow, blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          MapSnapshot(height: 120, seed: 3),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: p.surface.withValues(alpha: .94), borderRadius: AppRadius.rPill),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: p.success, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('Open now', style: context.tt.labelSmall!.copyWith(color: p.textPrimary)),
              ]),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: context.tt.titleMedium),
            const SizedBox(height: 8),
            _line(context, Icons.schedule_rounded, c.openHours),
            const SizedBox(height: 6),
            _line(context, Icons.location_on_outlined, c.address),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _stat(context, '$waiting', 'waiting now', p.primary, p.primarySoft)),
              const SizedBox(width: 10),
              Expanded(child: _stat(context, '~${q.avgMinutes} min', 'per patient', p.accent, p.accentSoft)),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: AppButton(label: 'Call', icon: Icons.call_rounded, size: AppButtonSize.medium, variant: AppButtonVariant.secondary, onPressed: () => showAppSnack(context, 'Calling ${c.phone}…', icon: Icons.call_rounded))),
              const SizedBox(width: 10),
              Expanded(child: AppButton(label: 'Directions', icon: Icons.near_me_rounded, size: AppButtonSize.medium, onPressed: () => showAppSnack(context, 'Opening directions to ${c.name}…', icon: Icons.near_me_rounded))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _line(BuildContext context, IconData i, String t) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(i, size: 16, color: context.pal.textTertiary),
        const SizedBox(width: 8),
        Expanded(child: Text(t, style: context.tt.bodySmall!.copyWith(color: context.pal.textSecondary))),
      ]);

  Widget _stat(BuildContext context, String v, String l, Color c, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(v, style: context.tt.titleLarge!.copyWith(color: c, fontWeight: FontWeight.w800))),
          Text(l, style: context.tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      );
}

/// Areas of expertise as soft chips.
class ExpertiseChips extends StatelessWidget {
  const ExpertiseChips({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final icons = [Icons.favorite_rounded, Icons.monitor_heart_rounded, Icons.bolt_rounded, Icons.bloodtype_rounded, Icons.health_and_safety_rounded, Icons.directions_run_rounded];
    final list = practiceDoctor.expertise;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < list.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: p.surface, borderRadius: AppRadius.rPill, border: Border.all(color: p.border)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icons[i % icons.length], size: 15, color: p.primary),
              const SizedBox(width: 6),
              Flexible(child: Text(list[i], style: context.tt.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          ),
      ]),
    );
  }
}

/// Horizontal reviews carousel with a rating summary tile first.
class ReviewsCarousel extends StatelessWidget {
  const ReviewsCarousel({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = practiceDoctor;
    return SizedBox(
      height: 178,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        itemCount: d.reviews.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Container(
              width: 130,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(26)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(d.rating.toStringAsFixed(1), style: context.tt.displaySmall!.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                Row(children: [for (var s = 0; s < 5; s++) Icon(s < d.rating.round() ? Icons.star_rounded : Icons.star_outline_rounded, size: 14, color: AppColors.star)]),
                Text('${fmtCount(d.reviewCount)} patient reviews', style: context.tt.labelMedium!.copyWith(color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            );
          }
          final r = d.reviews[i - 1];
          return Container(
            width: 270,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: p.border.withValues(alpha: .7)), boxShadow: p.isDark ? null : [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 17, backgroundColor: p.primarySoft, child: Text(r.author[0], style: context.tt.labelMedium!.copyWith(color: p.primary))),
                const SizedBox(width: 10),
                Expanded(child: Text(r.author, style: context.tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                RatingBadge(rating: r.rating),
              ]),
              const SizedBox(height: 10),
              Expanded(child: Text(r.text, style: context.tt.bodyMedium!.copyWith(height: 1.45), maxLines: 4, overflow: TextOverflow.ellipsis)),
              Text('${r.daysAgo} days ago', style: context.tt.bodySmall!.copyWith(color: p.textTertiary)),
            ]),
          );
        },
      ),
    );
  }
}

const _tips = <(String, String, String)>[
  ('Stay hydrated', 'Drink 8–10 glasses of water a day.', 'Water supports digestion, regulates body temperature and keeps your skin healthy. Carry a bottle with you and sip regularly — especially in the hot Gujarat summers. Add a pinch of salt and lemon after heavy sweating.'),
  ('Walk 30 minutes', 'A brisk daily walk lowers heart risk by 30%.', 'Regular brisk walking improves blood pressure, blood sugar and mood. Aim for 30 minutes, 5 days a week. Split it into three 10 minute walks if that is easier — it counts just the same.'),
  ('Sleep 7–8 hours', 'Good sleep strengthens immunity.', 'Keep a consistent bedtime, avoid screens 30 minutes before sleep and keep the room cool and dark. Poor sleep is linked to higher BP, weight gain and weaker immunity.'),
  ('Cut the salt', 'Less than 5 g of salt a day keeps BP in check.', 'Packaged snacks, pickles and papad are hidden sources of sodium. Use herbs, lemon and spices for flavour, and read nutrition labels when shopping.'),
];

class HealthTipBanner extends StatefulWidget {
  const HealthTipBanner({super.key});
  @override
  State<HealthTipBanner> createState() => _HealthTipBannerState();
}

class _HealthTipBannerState extends State<HealthTipBanner> {
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) setState(() => _i = (_i + 1) % _tips.length);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tip = _tips[_i];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: AppColors.gradientAccent, borderRadius: AppRadius.rXl, boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: .3), blurRadius: 20, offset: const Offset(0, 8))]),
      child: Row(children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: Column(
              key: ValueKey(_i),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HEALTH TIP', style: context.tt.labelSmall!.copyWith(color: Colors.white70, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(tip.$1, style: context.tt.titleLarge!.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(tip.$2, style: context.tt.bodySmall!.copyWith(color: Colors.white.withValues(alpha: .9)), maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                TapScale(
                  onTap: () => showAppBottomSheet<void>(context, title: tip.$1, builder: (ctx) => Text(tip.$3, style: ctx.tt.bodyLarge!.copyWith(color: ctx.pal.textSecondary, height: 1.6))),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.rPill),
                    child: Text('Read more', style: context.tt.labelMedium!.copyWith(color: AppColors.accent)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), shape: BoxShape.circle),
          child: const Center(child: SvgIcon('heart-pulse', size: 42, color: Colors.white)),
        ),
      ]),
    );
  }
}
