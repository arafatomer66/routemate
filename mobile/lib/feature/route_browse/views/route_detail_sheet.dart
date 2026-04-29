import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/network_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/helpers/format.dart';

class RouteDetailSheet extends StatelessWidget {
  final Map<String, dynamic> route;

  const RouteDetailSheet({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    final driver = route['driver'] as Map<String, dynamic>;
    final vehicle = route['vehicle'] as Map<String, dynamic>?;
    final ratingAvg = (driver['ratingAvg'] as num?)?.toDouble() ?? 0;
    final ratingCount = driver['ratingCount'] as int? ?? 0;
    final verified = driver['verificationStatus'] == 'approved';
    final distance = (route['distanceKm'] as num?)?.toDouble();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.surfaceMuted,
                  backgroundImage: driver['photoUrl'] != null
                      ? NetworkImage(driver['photoUrl'])
                      : null,
                  child: driver['photoUrl'] == null
                      ? const Icon(Icons.person,
                          color: AppColors.textPrimary, size: 26)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(driver['name'] ?? 'Driver',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified,
                              size: 18, color: AppColors.accent),
                        ],
                      ]),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.star,
                            size: 14, color: AppColors.textPrimary),
                        const SizedBox(width: 3),
                        Text(
                          ratingCount == 0
                              ? 'New driver'
                              : '${ratingAvg.toStringAsFixed(1)}  ($ratingCount)',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ]),
                    ],
                  ),
                ),
                if (distance != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(Format.distance(distance),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _stops(route),
            const SizedBox(height: 20),
            _metaGrid(route, vehicle),
            if ((route['notes'] as String?)?.isNotEmpty ?? false) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(route['notes'],
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.handshake, size: 18),
                label: const Text('Request to ride'),
                onPressed: () => _request(route['id'] as String),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stops(Map<String, dynamic> route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Row(children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(route['originLabel'] ?? 'Origin',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ]),
          Row(children: [
            const SizedBox(width: 5),
            Container(
              width: 2,
              height: 22,
              color: AppColors.border,
            ),
          ]),
          Row(children: [
            const Icon(Icons.location_on,
                size: 16, color: AppColors.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(route['destLabel'] ?? 'Destination',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _metaGrid(
      Map<String, dynamic> route, Map<String, dynamic>? vehicle) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
              child: _meta(Icons.access_time, 'Departs',
                  Format.dateTime(DateTime.parse(route['departAt'])))),
          const SizedBox(
              height: 36, child: VerticalDivider(color: AppColors.border)),
          Expanded(
              child: _meta(Icons.event_seat, 'Seats',
                  '${route['seatsAvailable']} open')),
          const SizedBox(
              height: 36, child: VerticalDivider(color: AppColors.border)),
          Expanded(
              child: _meta(
                  Icons.directions_car,
                  'Vehicle',
                  vehicle?['makeModel'] ??
                      route['vehicleType']?.toString() ??
                      '—')),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textPrimary),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4)),
        const SizedBox(height: 2),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Future<void> _request(String routeId) async {
    try {
      await NetworkService.instance.dio.post(
        ApiConstants.requests,
        data: {'routeId': routeId},
      );
      Get.back();
      Get.snackbar('Request sent', 'The driver will respond soon.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          backgroundColor: AppColors.primary,
          colorText: AppColors.onPrimary);
    } catch (e) {
      final s = e.toString();
      String msg = 'Could not send request.';
      if (s.contains('verification_required')) msg = 'Complete verification first.';
      if (s.contains('cannot_request_own_route')) msg = 'This is your own route.';
      Get.snackbar('Error', msg,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          backgroundColor: AppColors.danger,
          colorText: Colors.white);
    }
  }
}
