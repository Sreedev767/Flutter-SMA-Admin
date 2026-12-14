import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/design_system/components/feedback/app_badge.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../report/domain/entities/active_booking.dart';
import '../../../../report/domain/entities/daily_checkin_checkout.dart';

class TodayActivityPreviewCard extends StatelessWidget {
  final List<ActiveBooking> activeBookings;
  final List<DailyCheckinCheckout> movements;
  final bool isLoading;

  const TodayActivityPreviewCard({
    super.key,
    this.activeBookings = const [],
    this.movements = const [],
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Operational Activity",
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              InkWell(
                onTap: () => context.push('/reports/active-bookings'),
                borderRadius: AppRadius.borderSm,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'View All →',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.brandPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Live Room Allocations, Check-ins & Movement Statuses',
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (activeBookings.isEmpty && movements.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text('No active bookings or movements logged for today', style: TextStyle(color: colors.textSecondary)),
              ),
            )
          else ...[
            // Render top 4 active bookings preview
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeBookings.take(4).length,
              separatorBuilder: (_, _) => Divider(height: 16, color: colors.divider),
              itemBuilder: (context, index) {
                final booking = activeBookings[index];
                final checkInStr = booking.checkInDate != null ? booking.checkInDate.toString().substring(0, 10) : 'N/A';
                final checkOutStr = booking.checkOutDate != null ? booking.checkOutDate.toString().substring(0, 10) : 'N/A';
                final isPaid = booking.paymentStatus.toLowerCase() == 'paid';
                final occupantLabel = booking.occupants?.isNotEmpty == true ? booking.occupants! : 'Guest';

                return InkWell(
                  onTap: () => context.push('/reports/active-bookings'),
                  borderRadius: AppRadius.borderMd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.brandPrimary.withValues(alpha: 0.12),
                            borderRadius: AppRadius.borderMd,
                          ),
                          child: Icon(Icons.meeting_room_rounded, color: colors.brandPrimary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    booking.roomNumber != null && booking.roomNumber!.isNotEmpty
                                        ? 'Room ${booking.roomNumber}'
                                        : 'Booking #${booking.bookingId}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (booking.bedNumber != null && booking.bedNumber!.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '• Bed ${booking.bedNumber}',
                                      style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$occupantLabel • $checkInStr to $checkOutStr',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(color: colors.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AppBadge(
                              label: booking.bookingStatus.toUpperCase(),
                              variant: booking.bookingStatus.toLowerCase() == 'confirmed' ||
                                      booking.bookingStatus.toLowerCase() == 'checkedin'
                                  ? AppBadgeVariant.success
                                  : AppBadgeVariant.neutral,
                            ),
                            const SizedBox(height: 4),
                            AppBadge(
                              label: booking.paymentStatus.toUpperCase(),
                              variant: isPaid ? AppBadgeVariant.success : AppBadgeVariant.warning,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
