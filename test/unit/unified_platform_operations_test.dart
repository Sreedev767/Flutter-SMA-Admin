import 'package:admin_app/features/operations/domain/operations_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Unified Platform Spec — Dynamic Pricing & Nodal Split Payments', () {
    test('adjusts room rate dynamically by occupancy, season, and length of stay', () {
      final highDemand = PricingAndSplitCalculator.computeDynamicRate(
        baseRate: 2000,
        occupancyPercent: 90,
        stayNights: 2,
        isPeakSeason: true,
      );
      expect(highDemand, 2530.0); // 2000 * 1.15 * 1.10

      final longStayLowOcc = PricingAndSplitCalculator.computeDynamicRate(
        baseRate: 2000,
        occupancyPercent: 30,
        stayNights: 10,
      );
      expect(longStayLowOcc, 1656.0); // 2000 * 0.90 * 0.92
    });

    test('computes server-authoritative nodal split with commission and optional tax', () {
      final split = PricingAndSplitCalculator.computeNodalSplit(
        subtotal: 10000,
        taxEnabled: true,
        taxRatePercent: 12,
        commissionPercent: 5,
      );
      expect(split.tax, 1200.0);
      expect(split.gross, 11200.0);
      expect(split.commission, 500.0);
      expect(split.ownerNet, 10700.0);
    });
  });

  group('Unified Platform Spec — Priority Notification Tiers', () {
    test('enforces unmutable Tier 1 Critical alerts vs mutable Tier 2/3 alerts', () {
      const tier1 = PriorityAlertItem(
        notificationId: 1,
        tier: 1,
        eventType: 'DIGILOCKER_RESULT',
        title: 'DigiLocker KYC Verified',
        body: 'Check-in unlocked',
        isRead: false,
        createdAt: '2026-12-08T00:00:00Z',
      );
      const tier3 = PriorityAlertItem(
        notificationId: 2,
        tier: 3,
        eventType: 'GENERAL_NOTICE',
        title: 'Policy Update',
        body: 'Updated quiet hours',
        isRead: true,
        createdAt: '2026-12-08T00:00:00Z',
      );

      expect(tier1.isCritical, isTrue);
      expect(tier1.canMute, isFalse);
      expect(tier3.isCritical, isFalse);
      expect(tier3.canMute, isTrue);
    });
  });

  group('Unified Platform Spec — DigiLocker Gate, Owner Payouts & Premium AI Tier', () {
    test('enforces DigiLocker check-in gate and Owner-Only payout isolation', () {
      expect(
        ComplianceAndTierGuard.canActivatePhysicalCheckIn(
          digiLockerGateEnabled: true,
          isDigiLockerVerified: false,
        ),
        isFalse,
      );
      expect(
        ComplianceAndTierGuard.canActivatePhysicalCheckIn(
          digiLockerGateEnabled: true,
          isDigiLockerVerified: true,
        ),
        isTrue,
      );
      expect(
        ComplianceAndTierGuard.canActivatePhysicalCheckIn(
          digiLockerGateEnabled: false,
          isDigiLockerVerified: false,
        ),
        isTrue,
      );
      expect(ComplianceAndTierGuard.canAccessOwnerPayouts(isOwner: true), isTrue);
      expect(ComplianceAndTierGuard.canAccessOwnerPayouts(isOwner: false), isFalse);
      expect(ComplianceAndTierGuard.isPremiumTier('PREMIUM'), isTrue);
      expect(ComplianceAndTierGuard.isPremiumTier('BASIC'), isFalse);
    });

    test('parses linked accounts, split settlements, and premium AI payloads', () {
      final account = HostLinkedAccountModel.fromJson({
        'propertyId': 12,
        'linkedAccountId': 'acc_razorpay_991',
        'onboardingStatus': 'ACTIVE',
        'commissionPercent': 5.0,
      }, 12);
      expect(account.isLinked, isTrue);
      expect(account.commissionPercent, 5.0);

      final captured = SplitSettlementItem.fromJson({
        'paymentOrderId': 501,
        'propertyId': 12,
        'gatewayOrderId': 'order_abc123',
        'grossAmount': 11200,
        'taxAmount': 1200,
        'platformCommission': 500,
        'ownerNetAmount': 10700,
        'orderStatus': 'CAPTURED',
        'transferStatus': 'SETTLED',
      });
      expect(captured.canRefund, isTrue);

      final refunded = SplitSettlementItem.fromJson({
        'paymentOrderId': 502,
        'propertyId': 12,
        'orderStatus': 'REFUNDED',
        'transferStatus': 'REVERSED',
      });
      expect(refunded.canRefund, isFalse);

      final ai = PremiumIntelligenceOverview.fromJson({
        'subscriptionTier': 'PREMIUM',
        'roomAllocations': [
          {
            'roomId': 101,
            'roomNo': '204',
            'floorName': '2nd Floor',
            'vacantBeds': 2,
            'totalBeds': 4,
            'fitScore': 94,
            'recommendationTag': 'Optimal Match',
          },
        ],
        'riskProfiles': [
          {
            'occupantId': 77,
            'occupantName': 'Rohan Verma',
            'roomNo': '204',
            'overdueAmount': 6500,
            'isDigiLockerVerified': false,
            'riskScore': 82,
            'riskBand': 'HIGH',
          },
        ],
        'taskRouting': [
          {
            'taskId': 9,
            'title': 'AC Leakage',
            'roomNo': '204',
            'priority': 'High',
            'recommendedStaffName': 'Arjun K.',
            'recommendedStaffRole': 'Technician',
            'slaMinutes': 30,
          },
        ],
      });
      expect(ai.isUpgradeRequired, isFalse);
      expect(ai.roomAllocations.first.fitScore, 94);
      expect(ai.riskProfiles.first.riskBand, 'HIGH');
      expect(ai.taskRouting.first.slaMinutes, 30);
    });
  });
}
