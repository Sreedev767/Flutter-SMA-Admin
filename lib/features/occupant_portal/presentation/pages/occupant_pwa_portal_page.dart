import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../authentication/application/auth_state.dart';

/// Native Flutter Mobile Occupant Experience inside the unified DormIn App.
/// Owner, Staff, and Occupant all use this single Flutter mobile app with
/// role-adaptive navigation (Web is reserved exclusively for Company Super Admin).
class OccupantPwaPortalPage extends ConsumerStatefulWidget {
  final int? scannedPropertyId;
  final String? initialLookupQuery;

  const OccupantPwaPortalPage({
    super.key,
    this.scannedPropertyId,
    this.initialLookupQuery,
  });

  /// Returns `true` ONLY when an authenticated occupant session is active (`SEC-03`).
  ///
  /// Stay lookup by phone/code and all stay mutations are blocked client-side
  /// until either an authenticated occupant session is present or the backend
  /// OTP verification flow is integrated.
  static bool isVerifiedOccupantSession(AuthState authState) {
    return authState.isAuthenticated &&
        authState.user.role.trim().toLowerCase() == 'occupant' &&
        authState.user.userId > 0;
  }

  @override
  ConsumerState<OccupantPwaPortalPage> createState() =>
      _OccupantPwaPortalPageState();
}

class _OccupantPwaPortalPageState extends ConsumerState<OccupantPwaPortalPage> {
  int _activeTab = 0; // 0: Explore, 1: My Stay, 2: Support, 3: Alerts
  bool _loading = true;
  bool _submitting = false;
  String? _statusBanner;
  String? _errorMessage;

  List<Map<String, dynamic>> _properties = [];
  int? _selectedPropertyId;
  Map<String, dynamic>? _activeStay;
  final List<Map<String, String>> _stayAlerts = [
    {
      'tier': 'Tier 1 · KYC',
      'title': 'DigiLocker verification ready',
      'body':
          'Complete DigiLocker KYC before arrival. Only your verification flag is stored — zero raw Aadhaar or ID files.',
    },
    {
      'tier': 'Tier 2 · Rent',
      'title': 'Instant Nodal Split Receipts',
      'body':
          'Payments via Razorpay Route settle automatically to your host account with instant digital receipts.',
    },
  ];

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _lookupCtrl = TextEditingController();
  final _otpPhoneCtrl = TextEditingController();
  final _noticeDateCtrl = TextEditingController();
  final _ticketTitleCtrl = TextEditingController();
  final _ticketDescCtrl = TextEditingController();
  String _ticketCategory = 'Maintenance';

  bool get _hasVerifiedOccupantSession =>
      OccupantPwaPortalPage.isVerifiedOccupantSession(
        ref.read(authNotifierProvider),
      );

  bool _requireVerifiedOccupantSession() {
    if (_hasVerifiedOccupantSession) return true;
    setState(() {
      _errorMessage =
          'Occupant verification required. Stay lookup and mutations are disabled until OTP verification or occupant sign-in is completed.';
    });
    return false;
  }

  Future<void> _handleSwitchRole() async {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) {
      await ref.read(authNotifierProvider.notifier).logout();
    }
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedPropertyId = widget.scannedPropertyId;
    if (widget.initialLookupQuery != null &&
        widget.initialLookupQuery!.trim().isNotEmpty) {
      _lookupCtrl.text = widget.initialLookupQuery!.trim();
      _activeTab = 1;
    }
    _loadProperties();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _lookupCtrl.dispose();
    _otpPhoneCtrl.dispose();
    _noticeDateCtrl.dispose();
    _ticketTitleCtrl.dispose();
    _ticketDescCtrl.dispose();
    super.dispose();
  }

  void _pushAlert(String tier, String title, String body) {
    _stayAlerts.insert(0, {'tier': tier, 'title': title, 'body': body});
  }

  static Map<String, dynamic>? _asJsonMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  static List<Map<String, dynamic>> _extractMapListField(
    dynamic raw,
    String key,
  ) {
    final map = _asJsonMap(raw);
    if (map == null) return const [];
    final field = map[key];
    if (field is! List) return const [];
    final out = <Map<String, dynamic>>[];
    for (final item in field) {
      final entry = _asJsonMap(item);
      if (entry != null) out.add(entry);
    }
    return out;
  }

  static Map<String, dynamic>? _extractMapField(dynamic raw, String key) {
    final map = _asJsonMap(raw);
    if (map == null) return null;
    return _asJsonMap(map[key]);
  }

  static int? _readInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim());
    return null;
  }

  Future<void> _loadProperties() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.get(
        '/api/v1/Occupant/properties',
        queryParameters: _selectedPropertyId != null
            ? {'propertyId': _selectedPropertyId}
            : null,
      );
      final list = _extractMapListField(res.data, 'properties');
      if (!mounted) return;
      setState(() {
        _properties = list;
        if (_selectedPropertyId == null && list.isNotEmpty) {
          _selectedPropertyId = _readInt(list.first['propertyId']);
        }
        _loading = false;
      });
      if (_lookupCtrl.text.trim().isNotEmpty && _hasVerifiedOccupantSession) {
        await _lookupStay();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage =
            'Unable to reach property catalog right now. Please check your connection.';
      });
    }
  }

  Future<void> _lookupStay() async {
    if (!_requireVerifiedOccupantSession()) return;
    final q = _lookupCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.get(
        '/api/v1/Occupant/stays/lookup',
        queryParameters: {'query': q},
      );
      final stays = _extractMapListField(res.data, 'stays');
      if (!mounted) return;
      if (stays.isEmpty) {
        setState(
          () => _errorMessage = 'No booking found for "$q". Check code or phone.',
        );
      } else {
        setState(() {
          _activeStay = stays.first;
          _noticeDateCtrl.text = '${stays.first['checkOutDate'] ?? ''}';
          _statusBanner =
              'Loaded stay ${stays.first['bookingCode'] ?? ''} at ${stays.first['propertyName'] ?? ''}.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not look up stay right now.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitBooking(int propertyId, int roomId) async {
    if (!_requireVerifiedOccupantSession()) return;
    if (propertyId <= 0 || roomId <= 0) {
      setState(() => _errorMessage = 'Invalid property or room selection.');
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Enter your full name and mobile number.');
      return;
    }
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.post(
        '/api/v1/Occupant/bookings',
        data: {
          'propertyId': propertyId,
          'roomId': roomId,
          'occupantName': _nameCtrl.text.trim(),
          'occupantPhone': _phoneCtrl.text.trim(),
          'stayUnits': 1,
        },
      );
      if (!mounted) return;
      final booking = _extractMapField(res.data, 'booking');
      if (booking == null) {
        setState(
          () => _errorMessage =
              'Unexpected booking response from server. Please refresh.',
        );
        return;
      }
      setState(() {
        _activeStay = booking;
        _noticeDateCtrl.text = '${booking['checkOutDate'] ?? ''}';
        _activeTab = 1;
        _statusBanner =
            'Booking ${booking['bookingCode'] ?? ''} confirmed! Verify DigiLocker KYC before check-in.';
        _pushAlert(
          'Tier 1 · Booking',
          'Booking ${booking['bookingCode'] ?? ''} Confirmed',
          'Complete DigiLocker verification inside My Stay to unlock physical check-in.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not create booking right now.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _completeDigiLocker() async {
    if (!_requireVerifiedOccupantSession()) return;
    final bookingId = _readInt(_activeStay?['bookingId']);
    if (bookingId == null) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.post('/api/v1/Occupant/stays/$bookingId/digilocker');
      if (!mounted) return;
      final updated = _extractMapField(res.data, 'booking');
      setState(() {
        _activeStay = updated ?? _activeStay;
        _statusBanner =
            'DigiLocker KYC Verified (${_activeStay?['digiLockerIssuerToken'] ?? ''}). Check-in unlocked.';
        _pushAlert(
          'Tier 1 · KYC',
          'DigiLocker Verified',
          'Issuer token ${_activeStay?['digiLockerIssuerToken'] ?? ''} recorded. Zero raw ID stored.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'DigiLocker verification failed.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _payRentSplit() async {
    if (!_requireVerifiedOccupantSession()) return;
    final bookingId = _readInt(_activeStay?['bookingId']);
    if (bookingId == null) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.post('/api/v1/Occupant/stays/$bookingId/pay');
      if (!mounted) return;
      final updated = _extractMapField(res.data, 'booking');
      setState(() {
        _activeStay = updated ?? _activeStay;
        _statusBanner =
            'Payment settled via Razorpay Route split. Receipt ready in My Stay.';
        _pushAlert(
          'Tier 1 · Payment',
          'Rent Settled (₹${_activeStay?['totalAmountInr'] ?? 0})',
          'Split settlement completed via nodal aggregator. Digital receipt generated.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Payment checkout could not complete.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitCheckOutNotice() async {
    if (!_requireVerifiedOccupantSession()) return;
    final bookingId = _readInt(_activeStay?['bookingId']);
    if (bookingId == null) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final requested = _noticeDateCtrl.text.trim().isNotEmpty
          ? _noticeDateCtrl.text.trim()
          : '${_activeStay?['checkOutDate'] ?? ''}';
      await dio.post(
        '/api/v1/Occupant/stays/$bookingId/checkout-notice',
        data: {'requestedDate': requested},
      );
      if (!mounted) return;
      setState(() {
        _statusBanner =
            'Check-out notice for $requested sent to ${_activeStay?['propertyName'] ?? ''}.';
        _pushAlert(
          'Tier 2 · Notice',
          'Check-Out Notice Sent',
          'Requested departure date $requested logged with front desk.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not submit check-out notice.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _raiseTicket() async {
    if (!_requireVerifiedOccupantSession()) return;
    final propId =
        _readInt(_activeStay?['propertyId']) ?? _selectedPropertyId;
    if (propId == null || _ticketTitleCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Enter a short issue title.');
      return;
    }
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final title = _ticketTitleCtrl.text.trim();
      await dio.post(
        '/api/v1/Occupant/tickets',
        data: {
          'propertyId': propId,
          'roomNumber': _activeStay?['roomNumber'] ?? 'Front Desk',
          'category': _ticketCategory,
          'priority': 'High',
          'title': title,
          'description': _ticketDescCtrl.text.trim(),
          'raisedBy': _activeStay?['occupantName'] ?? _nameCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      _ticketTitleCtrl.clear();
      _ticketDescCtrl.clear();
      setState(() {
        _statusBanner = 'Request sent straight to your property staff queue.';
        _pushAlert(
          'Tier 2 · $_ticketCategory',
          title,
          'Assigned to property operations team for fast resolution.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Unable to submit request.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isVerifiedSession =
        OccupantPwaPortalPage.isVerifiedOccupantSession(authState);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final fg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DormIn',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            const Text(
              'Occupant Stay · DigiLocker & Split Pay',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _handleSwitchRole,
            child: const Text(
              'Switch Role',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.brandRose,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CupertinoActivityIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_statusBanner != null) ...[
                    IosG2Card(
                      padding: const EdgeInsets.all(12),
                      backgroundColor: const Color(0xFFF0FDF4),
                      borderColor: const Color(0xFFBBF7D0),
                      child: Text(
                        _statusBanner!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_errorMessage != null) ...[
                    IosG2Card(
                      padding: const EdgeInsets.all(12),
                      backgroundColor: const Color(0xFFFEF2F2),
                      borderColor: const Color(0xFFFECACA),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_activeTab == 0) _buildExploreTab(isVerifiedSession),
                  if (_activeTab == 1) _buildStayTab(isVerifiedSession),
                  if (_activeTab == 2) _buildSupportTab(isVerifiedSession),
                  if (_activeTab == 3) _buildAlertsTab(isVerifiedSession),
                ],
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _activeTab,
        selectedItemColor: AppColors.brandRose,
        onTap: (idx) => setState(() => _activeTab = idx),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.compass),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.checkmark_shield),
            label: 'My Stay',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.wrench),
            label: 'Support',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bell),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationRequiredCard({required String featureLabel}) {
    return IosG2Card(
      key: const Key('occupant_otp_guard_card'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                CupertinoIcons.lock_shield_fill,
                color: AppColors.brandRose,
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Occupant Verification Required',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'To protect resident privacy, $featureLabel requires a verified occupant session. Phone/booking lookup without OTP verification is disabled.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          IosG2TextField(
            label: 'Registered Mobile Number',
            hintText: '+91 98470 12345',
            prefixIcon: CupertinoIcons.phone,
            controller: _otpPhoneCtrl,
            keyboardType: TextInputType.phone,
            enabled: false,
          ),
          const SizedBox(height: 12),
          const IosG2Button(
            key: Key('occupant_otp_stub_button'),
            label: 'Send OTP (Pending Backend Integration)',
            leadingIcon: CupertinoIcons.chat_bubble_2_fill,
            onPressed: null,
          ),
          const SizedBox(height: 10),
          IosG2Button(
            key: const Key('occupant_signin_button'),
            label: 'Sign In with Occupant Account',
            variant: IosG2ButtonVariant.secondary,
            onPressed: _handleSwitchRole,
          ),
        ],
      ),
    );
  }

  Widget _buildExploreTab(bool isVerifiedSession) {
    if (_properties.isEmpty) {
      return const IosG2Card(
        padding: EdgeInsets.all(20),
        child: Text('No published properties available right now.'),
      );
    }

    final current = _properties.firstWhere(
      (p) => _readInt(p['propertyId']) == _selectedPropertyId,
      orElse: () => _properties.first,
    );
    final rooms = _extractMapListField(current, 'rooms');
    final propId = _readInt(current['propertyId']) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isVerifiedSession) ...[
          IosG2Card(
            key: const Key('occupant_explore_readonly_banner'),
            padding: const EdgeInsets.all(12),
            backgroundColor: const Color(0xFFFFFBEB),
            borderColor: const Color(0xFFFDE68A),
            child: const Text(
              'Read-only catalog preview. Verify via Occupant OTP (pending backend) or sign in as an Occupant to book rooms.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF92400E),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _properties.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final prop = _properties[idx];
              final id = _readInt(prop['propertyId']) ?? 0;
              final selected = id == propId;
              return ChoiceChip(
                selected: selected,
                label: Text('${prop['propertyName'] ?? 'Property'}'),
                onSelected: (_) => setState(() => _selectedPropertyId = id),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        IosG2Card(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${current['propertyName'] ?? 'Property'}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${current['propertyTypeName'] ?? ''} · ${current['city'] ?? ''}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              if (isVerifiedSession) ...[
                const SizedBox(height: 14),
                IosG2TextField(
                  label: 'Your Full Name',
                  hintText: 'e.g., Meera Das',
                  prefixIcon: CupertinoIcons.person,
                  controller: _nameCtrl,
                ),
                const SizedBox(height: 12),
                IosG2TextField(
                  label: 'Mobile Number',
                  hintText: '+91 98470 12345',
                  prefixIcon: CupertinoIcons.phone,
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final room in rooms) ...[
          IosG2Card(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Room ${room['roomNumber']} · ${room['roomType']}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${room['effectiveRateInr'] ?? room['baseRateInr']} · ${room['availableBeds'] ?? 0} available',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IosG2Button(
                  label: isVerifiedSession ? 'Book' : 'Verify to Book',
                  expand: false,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  isLoading: _submitting,
                  onPressed: isVerifiedSession
                      ? () {
                          final roomId = _readInt(room['roomId']) ?? 0;
                          if (roomId > 0) {
                            _submitBooking(propId, roomId);
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildStayTab(bool isVerifiedSession) {
    if (!isVerifiedSession) {
      return _buildVerificationRequiredCard(
        featureLabel: 'stay lookup, DigiLocker KYC, rent payment, and notices',
      );
    }

    if (_activeStay == null) {
      return IosG2Card(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Find Your Booking',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            IosG2TextField(
              label: 'Booking Code or Mobile',
              hintText: 'DRM-701 or +91 ...',
              prefixIcon: CupertinoIcons.search,
              controller: _lookupCtrl,
            ),
            const SizedBox(height: 12),
            IosG2Button(
              label: 'Look Up Stay',
              isLoading: _submitting,
              onPressed: _lookupStay,
            ),
          ],
        ),
      );
    }

    final verified = _activeStay!['isDigiLockerVerified'] == true;
    final paid = _activeStay!['paymentStatus'] == 'Paid';

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_activeStay!['bookingCode']} · ${_activeStay!['propertyName']}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 4),
          Text(
            '${_activeStay!['occupantName']}',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            verified
                ? 'DigiLocker KYC Verified (${_activeStay!['digiLockerIssuerToken']})'
                : 'DigiLocker KYC Pending — Required before physical check-in',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: verified
                  ? const Color(0xFF059669)
                  : const Color(0xFFD97706),
            ),
          ),
          const SizedBox(height: 14),
          if (!verified) ...[
            IosG2Button(
              label: 'Verify Identity via DigiLocker',
              isLoading: _submitting,
              onPressed: _completeDigiLocker,
            ),
            const SizedBox(height: 10),
          ],
          if (!paid)
            IosG2Button(
              label: 'Pay ₹${_activeStay!['totalAmountInr']} (Razorpay Route)',
              isLoading: _submitting,
              onPressed: _payRentSplit,
            )
          else
            const Text(
              'Payment Settled · Receipt Available',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF059669),
              ),
            ),
          const SizedBox(height: 16),
          IosG2TextField(
            label: 'Check-Out Notice Date',
            hintText: 'YYYY-MM-DD',
            prefixIcon: CupertinoIcons.calendar,
            controller: _noticeDateCtrl,
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _submitting ? null : _submitCheckOutNotice,
            child: const Text('Submit Check-Out Notice'),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportTab(bool isVerifiedSession) {
    if (!isVerifiedSession) {
      return _buildVerificationRequiredCard(
        featureLabel: 'maintenance and room service requests',
      );
    }

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Raise Maintenance or Room Service Request',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['Maintenance', 'Room Service', 'Housekeeping']
                .map(
                  (c) => ChoiceChip(
                    selected: _ticketCategory == c,
                    label: Text(c),
                    onSelected: (_) => setState(() => _ticketCategory = c),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            label: 'Issue Title',
            hintText: 'e.g., AC cooling issue or laundry request',
            prefixIcon: CupertinoIcons.wrench,
            controller: _ticketTitleCtrl,
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            label: 'Details',
            hintText: 'Room number & brief note',
            prefixIcon: CupertinoIcons.doc_text,
            controller: _ticketDescCtrl,
          ),
          const SizedBox(height: 14),
          IosG2Button(
            label: 'Submit Request',
            isLoading: _submitting,
            onPressed: _raiseTicket,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsTab(bool isVerifiedSession) {
    if (!isVerifiedSession) {
      return _buildVerificationRequiredCard(
        featureLabel: 'stay alerts and payment notifications',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final alert in _stayAlerts) ...[
          IosG2Card(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert['tier'] ?? 'Alert',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRose,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert['body'] ?? '',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
