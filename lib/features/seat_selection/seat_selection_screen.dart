import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/shared/widgets/car_seat_diagram.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/ride_session.dart';

class SeatSelectionScreen extends ConsumerStatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  ConsumerState<SeatSelectionScreen> createState() =>
      _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends ConsumerState<SeatSelectionScreen> {
  late int _seats;

  @override
  void initState() {
    super.initState();
    _seats = ref.read(rideSessionProvider).seatCount;
  }

  @override
  Widget build(BuildContext context) {
    final isSix = _seats >= 6;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryLime.withValues(alpha: 0.09),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                StaggeredEntrance(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: [
                          Material(
                            color: AppColors.warmCard,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.pop(context),
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(Icons.arrow_back, size: 18),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            'Select Seats',
                            style: AppTextStyles.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: _SeatToggle(
                        seats: _seats,
                        onChanged: (s) => setState(() => _seats = s),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: StaggeredEntrance(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CarSeatDiagram(seats: _seats),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          isSix ? 'Large / XL SUV' : 'Standard Sedan',
                          style: AppTextStyles.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                          child: Text(
                            isSix
                                ? 'Spacious seating for up to 6 passengers. Perfect for groups or extra luggage.'
                                : 'Comfortable seating for up to 4 passengers. Ideal for everyday rides.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                StaggeredEntrance(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            ref
                                .read(rideSessionProvider.notifier)
                                .setSeatCount(_seats);
                            Navigator.pushNamed(context, AppRoutes.routeEntry);
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            backgroundColor: AppColors.primaryLime,
                            foregroundColor: AppColors.onPrimaryLime,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Set Pickup & Drop-off →',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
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
}

class _SeatToggle extends StatelessWidget {
  const _SeatToggle({required this.seats, required this.onChanged});

  final int seats;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.toggleTrack,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.08)),
      ),
      child: Row(
        children: [
          _pill('4 Seats', seats == 4, () => onChanged(4)),
          _pill('6 Seats', seats == 6, () => onChanged(6)),
        ],
      ),
    );
  }

  Expanded _pill(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: active ? AppColors.primaryLime : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active
                    ? AppColors.onPrimaryLime
                    : const Color(0xFF666666),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
