import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/shared/widgets/handoff_bottom_sheet.dart';
import 'package:rydar/shared/widgets/motion/entrance_delay.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/route_preview_map.dart';
import 'package:rydar/shared/widgets/rydar_top_bar.dart';
import 'package:rydar/state/ride_session.dart';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  void _openRouteEntry(BuildContext context) {
    Navigator.pushReplacementNamed(context, AppRoutes.routeEntry);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(rideSessionProvider);
    final quotes = session.quotes;
    final selected = session.selectedQuote;
    final dropoff = session.dropoff;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const RydarTopBar(title: 'RYDAR'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StaggeredEntrance(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Rides',
                      style: AppTextStyles.textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${quotes.length} options found',
                      style: AppTextStyles.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (dropoff != null)
                      _CompactRouteBar(
                        pickupLabel: _shortLabel(session.pickup),
                        dropoffLabel: _shortLabel(dropoff),
                        onTap: () => _openRouteEntry(context),
                      ),
                  ],
                ),
              ),
              if (session.activeRouting != null && dropoff != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: RoutePreviewMap(
                    pickup: session.pickup,
                    dropoff: dropoff,
                    routing: session.activeRouting!,
                    mapHeight: 140,
                    showMeta: true,
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Row(
                  children: [
                    Text(
                      'Choose the best match',
                      style: AppTextStyles.textTheme.labelLarge?.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLime.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.primaryLime.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        session.mode?.homeCardTitle ?? 'Ride',
                        style: AppTextStyles.textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryLime,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: quotes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final quote = quotes[i];
                    return entranceAt(
                      i + 2,
                      _QuoteCard(
                        quote: quote,
                        selected: selected?.providerCode == quote.providerCode,
                        onTap: () {
                          ref
                              .read(rideSessionProvider.notifier)
                              .selectQuote(quote);
                          final payload = HandoffPayload(
                            providerCode: quote.providerCode,
                            providerName: quote.providerName,
                            mode: session.mode!,
                            pickup: session.pickup,
                            dropoff: dropoff!,
                            quote: quote,
                            seatCount: session.seatCount,
                          );
                          ref
                              .read(rideSessionProvider.notifier)
                              .setHandoff(payload);
                          HandoffBottomSheet.show(context, payload);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _shortLabel(LocationPoint point) {
    final name = point.name;
    final address = point.address;
    if (address.isNotEmpty && address != name) {
      final combined = '$name, $address';
      return combined.length > 28 ? '${combined.substring(0, 26)}…' : combined;
    }
    return name.length > 28 ? '${name.substring(0, 26)}…' : name;
  }
}

class _CompactRouteBar extends StatelessWidget {
  const _CompactRouteBar({
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.onTap,
  });

  final String pickupLabel;
  final String dropoffLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.warmCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color.fromRGBO(255, 220, 120, 0.08),
            ),
          ),
          child: Row(
            children: [
              const _RouteDot(color: AppColors.secondaryCyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pickupLabel,
                  style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
              Expanded(
                child: Text(
                  dropoffLabel,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const _RouteDot(color: Color(0xFFFF6666)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteDot extends StatelessWidget {
  const _RouteDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.quote,
    required this.selected,
    required this.onTap,
  });

  final ProviderQuote quote;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = _QuoteBadge.fromLabel(quote.label);
    final color = quote.brandColor ?? AppColors.primaryLime;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.warmCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.primaryLime.withValues(alpha: 0.4)
                  : badge.isBestValue
                  ? AppColors.primaryLime.withValues(alpha: 0.25)
                  : const Color.fromRGBO(255, 220, 120, 0.07),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.2)),
                    ),
                    child: Center(
                      child: Icon(
                        quote.mode == RideMode.motorcycle
                            ? Icons.two_wheeler
                            : Icons.directions_car,
                        color: color,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Text(
                              quote.providerName,
                              style: AppTextStyles.textTheme.labelLarge
                                  ?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            if (badge.label.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badge.background,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  badge.label,
                                  style: AppTextStyles.textTheme.labelSmall
                                      ?.copyWith(
                                        color: badge.foreground,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${quote.rideType} · ${quote.distanceKm.toStringAsFixed(1)} km',
                          style: AppTextStyles.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.fare(quote.estimatedFare),
                        style: AppTextStyles.priceDisplay.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${quote.durationMinutes} min',
                        style: AppTextStyles.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                color: Color.fromRGBO(255, 220, 120, 0.06),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Choose this ride ->',
                  style: AppTextStyles.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryLime,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuoteBadge {
  const _QuoteBadge({
    required this.label,
    required this.background,
    required this.foreground,
    required this.isBestValue,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool isBestValue;

  factory _QuoteBadge.fromLabel(QuoteLabel label) {
    switch (label) {
      case QuoteLabel.cheapest:
        return const _QuoteBadge(
          label: 'Cheapest',
          background: Color(0x264ADE80),
          foreground: Color(0xFF4ADE80),
          isBestValue: false,
        );
      case QuoteLabel.fastest:
        return const _QuoteBadge(
          label: 'Fastest',
          background: Color(0x26FBBF24),
          foreground: Color(0xFFFBBF24),
          isBestValue: false,
        );
      case QuoteLabel.bestValue:
        return const _QuoteBadge(
          label: 'Best Value',
          background: Color(0x26CAFC42),
          foreground: AppColors.primaryLime,
          isBestValue: true,
        );
      case QuoteLabel.none:
        return const _QuoteBadge(
          label: '',
          background: Colors.transparent,
          foreground: AppColors.onSurface,
          isBestValue: false,
        );
    }
  }
}
