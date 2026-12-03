import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediq/core/router/routes.dart';
import 'package:mediq/core/widgets/widgets.dart';
import 'package:mediq/data/repositories/providers.dart';

import '../widgets/home_header.dart';
import '../widgets/home_sections.dart';
import '../widgets/live_queue_card.dart';
import '../widgets/upcoming_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.of(context).padding.top;
    final appts = ref.watch(appointmentsProvider);
    final next = ref.watch(nextAppointmentProvider);
    const h = EdgeInsets.symmetric(horizontal: AppSpacing.screenH);

    Widget stagger(int i, Widget w) => w.animate().fadeIn(delay: (70 * i).ms, duration: 420.ms).slideY(begin: .08, end: 0, delay: (70 * i).ms, duration: 420.ms, curve: Curves.easeOutCubic);

    final showQueue = next != null && next.isToday && next.type == ConsultType.inClinic;

    return RefreshIndicator(
      color: context.pal.primary,
      onRefresh: () async {
        ref.invalidate(appointmentsProvider);
        await ref.read(appointmentsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: top + 12, bottom: 130),
        children: [
          stagger(0, const Padding(padding: h, child: HomeHeader())),
          const SizedBox(height: 20),
          stagger(1, const Padding(padding: h, child: DoctorHeroCard())),
          const SizedBox(height: 24),
          if (appts.isLoading && !appts.hasValue)
            const Padding(padding: h, child: ShimmerBox(height: 150, radius: 28))
          else if (appts.hasError)
            Padding(
              padding: h,
              child: AppCard(
                child: Row(children: [
                  Icon(Icons.cloud_off_rounded, color: context.pal.accent),
                  const SizedBox(width: 12),
                  const Expanded(child: Text("Couldn't load your appointments")),
                  TextButton(onPressed: () => ref.invalidate(appointmentsProvider), child: const Text('Retry')),
                ]),
              ),
            )
          else if (appts.hasValue) ...[
            if (showQueue) ...[
              stagger(2, Padding(padding: h, child: LiveQueueCard(appointment: next))),
              const SizedBox(height: 16),
            ],
            SectionHeader(title: 'Upcoming visit', action: 'View all', onAction: () => context.go(Routes.appointments)),
            const SizedBox(height: 12),
            stagger(3, Padding(padding: h, child: next == null ? const NoUpcomingCard() : UpcomingAppointmentCard(appointment: next))),
          ],
          const SizedBox(height: 28),
          const SectionHeader(title: 'Your care', subtitle: 'Everything with Dr. Patel in one place'),
          const SizedBox(height: 14),
          stagger(4, const CareBento()),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Today at the clinic'),
          const SizedBox(height: 14),
          stagger(5, const Padding(padding: h, child: ClinicTodayCard())),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Expertise'),
          const SizedBox(height: 14),
          stagger(6, const ExpertiseChips()),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Patient stories', subtitle: 'What patients say about Dr. Patel'),
          const SizedBox(height: 14),
          stagger(7, const ReviewsCarousel()),
          const SizedBox(height: 28),
          stagger(8, const Padding(padding: h, child: HealthTipBanner())),
        ],
      ),
    );
  }
}
