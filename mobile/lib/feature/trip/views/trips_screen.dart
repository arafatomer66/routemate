import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/trips_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/helpers/format.dart';
import '../../chat/views/chat_screen.dart';
import 'rating_dialog.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(TripsController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activity'),
          bottom: const TabBar(
            tabAlignment: TabAlignment.start,
            isScrollable: true,
            tabs: [
              Tab(text: 'Trips'),
              Tab(text: 'My requests'),
              Tab(text: 'Inbox'),
            ],
          ),
        ),
        body: Obx(() => c.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: c.refreshAll,
                child: TabBarView(
                  children: [
                    _tripsTab(c),
                    _myRequestsTab(c),
                    _inboxTab(c),
                  ],
                ),
              )),
      ),
    );
  }

  Widget _tripsTab(TripsController c) {
    if (c.trips.isEmpty) return _empty(Icons.directions_car_outlined, 'No trips yet.');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemBuilder: (_, i) {
        final t = c.trips[i];
        final route = t['route'] as Map<String, dynamic>;
        final driver = t['driver'] as Map<String, dynamic>;
        final rider = (t['request'] as Map<String, dynamic>)['rider']
            as Map<String, dynamic>;
        final status = t['status'] as String;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                _statusPill(status),
                const Spacer(),
                Text(Format.dateTime(DateTime.parse(route['departAt'])),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ]),
              const SizedBox(height: 12),
              Text('${route['originLabel']} → ${route['destLabel']}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                'Driver ${driver['name'] ?? '—'}  •  Rider ${rider['name'] ?? '—'}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: _tripActions(c, t, status)),
            ],
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: c.trips.length,
    );
  }

  List<Widget> _tripActions(
      TripsController c, Map<String, dynamic> t, String status) {
    final list = <Widget>[];
    final tripId = t['id'] as String;
    final driver = t['driver'] as Map<String, dynamic>;
    final rider = (t['request'] as Map<String, dynamic>)['rider']
        as Map<String, dynamic>;
    final tripStarted = status == 'started' || status == 'completed';

    list.add(OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      icon: const Icon(Icons.chat_bubble_outline, size: 14),
      label: const Text('Chat'),
      onPressed: () => Get.to(() => ChatScreen(
            tripId: tripId,
            otherName:
                '${driver['name'] ?? 'Driver'} / ${rider['name'] ?? 'Rider'}',
            tripStarted: tripStarted,
          )),
    ));

    Widget pill(String label, VoidCallback onPressed, {bool primary = true}) {
      final style = primary
          ? FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            )
          : null;
      return primary
          ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
          : TextButton(onPressed: onPressed, child: Text(label));
    }

    if (status == 'confirmed') {
      list.add(pill('Start trip', () => c.startTrip(tripId)));
      list.add(pill('Cancel', () => c.cancelTrip(tripId), primary: false));
    }
    if (status == 'started') {
      list.add(pill('Complete', () => c.completeTrip(tripId)));
    }
    if (status == 'completed') {
      list.add(pill(
          'Rate',
          () => Get.dialog(RatingDialog(
                tripId: tripId,
                otherName: '${driver['name'] ?? rider['name']}',
              ))));
    }
    return list;
  }

  Widget _myRequestsTab(TripsController c) {
    if (c.requests.isEmpty) return _empty(Icons.hourglass_empty, 'No requests yet.');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemBuilder: (_, i) {
        final r = c.requests[i];
        final route = r['route'] as Map<String, dynamic>;
        final driver = route['driver'] as Map<String, dynamic>;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            const Icon(Icons.alt_route, color: AppColors.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${route['originLabel']} → ${route['destLabel']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                      '${driver['name'] ?? '—'}  •  ${Format.dateTime(DateTime.parse(route['departAt']))}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  _statusPill(r['status']),
                ],
              ),
            ),
            if (r['status'] == 'pending')
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => c.cancelRequest(r['id']),
              ),
          ]),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: c.requests.length,
    );
  }

  Widget _inboxTab(TripsController c) {
    if (c.inbox.isEmpty) return _empty(Icons.inbox_outlined, 'No incoming requests.');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      itemBuilder: (_, i) {
        final r = c.inbox[i];
        final rider = r['rider'] as Map<String, dynamic>;
        final route = r['route'] as Map<String, dynamic>;
        final pending = r['status'] == 'pending';
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surfaceMuted,
                    backgroundImage: rider['photoUrl'] != null
                        ? NetworkImage(rider['photoUrl'])
                        : null,
                    child: rider['photoUrl'] == null
                        ? const Icon(Icons.person,
                            color: AppColors.textPrimary, size: 22)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rider['name'] ?? 'Rider',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(
                            '${route['originLabel']} → ${route['destLabel']}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  if (!pending) _statusPill(r['status']),
                ]),
                const SizedBox(height: 10),
                Text(Format.dateTime(DateTime.parse(route['departAt'])),
                    style: const TextStyle(
                        color: AppColors.textTertiary, fontSize: 12)),
                if (pending) ...[
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => c.decide(r['id'], 'approve'),
                        child: const Text('Approve'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => c.decide(r['id'], 'decline'),
                        child: const Text('Decline'),
                      ),
                    ),
                  ]),
                ],
              ]),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: c.inbox.length,
    );
  }

  Widget _empty(IconData icon, String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppColors.textTertiary, size: 30),
              ),
              const SizedBox(height: 12),
              Text(msg,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
            ],
          ),
        ),
      );

  Widget _statusPill(dynamic status) {
    final s = status?.toString() ?? '';
    final color = _statusColor(s);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(s,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Color _statusColor(String s) => switch (s) {
        'confirmed' => AppColors.accent,
        'started' => AppColors.warning,
        'completed' => AppColors.success,
        'cancelled' => AppColors.danger,
        'pending' => AppColors.warning,
        'approved' => AppColors.success,
        _ => AppColors.textSecondary,
      };
}
