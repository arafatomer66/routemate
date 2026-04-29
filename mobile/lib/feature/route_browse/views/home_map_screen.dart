import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../controllers/route_browse_controller.dart';
import '../../../config/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/helpers/format.dart';
import 'route_detail_sheet.dart';

class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({super.key});

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  MapLibreMapController? _map;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RouteBrowseController>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Obx(() => MapLibreMap(
                styleString: 'https://demotiles.maplibre.org/style.json',
                initialCameraPosition: CameraPosition(
                    target: LatLng(c.myLat.value, c.myLng.value), zoom: 12),
                myLocationEnabled: true,
                onMapCreated: (m) => _map = m,
                onStyleLoadedCallback: () => _drawMarkers(c),
                trackCameraPosition: true,
              )),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: _searchHeader(c),
          ),
          Positioned(
            right: 16,
            bottom: 230,
            child: _circleAction(
              icon: Icons.my_location,
              onTap: () async {
                await c.fetchNearby();
                if (_map != null) {
                  _map!.animateCamera(CameraUpdate.newLatLngZoom(
                      LatLng(c.myLat.value, c.myLng.value), 14));
                }
              },
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.30,
            minChildSize: 0.18,
            maxChildSize: 0.85,
            snap: true,
            snapSizes: const [0.30, 0.85],
            builder: (_, scroll) => _routesSheet(c, scroll),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 200),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final posted = await Get.toNamed(Routes.postRoute);
            if (posted == true) c.fetchNearby();
          },
          icon: const Icon(Icons.add),
          label: const Text('Post a route'),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _searchHeader(RouteBrowseController c) {
    return Material(
      color: AppColors.surface,
      elevation: 6,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: c.fetchNearby,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.search, size: 22),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Where are you headed?',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.tune, size: 14),
                    SizedBox(width: 4),
                    Text('Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleAction({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: AppColors.surface,
      elevation: 4,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: AppColors.textPrimary),
        ),
      ),
    );
  }

  Widget _routesSheet(RouteBrowseController c, ScrollController scroll) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(0, -4)),
        ],
      ),
      child: Obx(() {
        return CustomScrollView(
          controller: scroll,
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 8),
                child: Center(
                  child: SizedBox(
                    width: 40,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Text(
                      'Nearby routes',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '${c.routes.length} active',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            if (c.isLoading.value)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (c.routes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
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
                        child: const Icon(Icons.no_transfer,
                            color: AppColors.textTertiary, size: 30),
                      ),
                      const SizedBox(height: 12),
                      const Text('No routes near you yet.',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      const Text(
                        'Try expanding your search or post a route yourself.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList.separated(
                itemBuilder: (_, i) => _routeRow(c.routes[i]),
                separatorBuilder: (_, __) => const Divider(
                    indent: 20, endIndent: 20, color: AppColors.border),
                itemCount: c.routes.length,
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      }),
    );
  }

  Widget _routeRow(Map<String, dynamic> r) {
    final driver = r['driver'] as Map<String, dynamic>;
    final dist = (r['distanceKm'] as num?)?.toDouble() ?? 0;
    final verified = driver['verificationStatus'] == 'approved';
    return InkWell(
      onTap: () => _openSheet(r),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.directions_car,
                  color: AppColors.textPrimary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${r['originLabel']} → ${r['destLabel']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Text(driver['name'] ?? '—',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    if (verified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified,
                          size: 13, color: AppColors.accent),
                    ],
                    const Text(' • ',
                        style:
                            TextStyle(color: AppColors.textTertiary, fontSize: 13)),
                    Text(
                        Format.dateTime(DateTime.parse(r['departAt'])),
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ]),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Format.distance(dist),
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${r['seatsAvailable']} seat${r['seatsAvailable'] == 1 ? '' : 's'}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _drawMarkers(RouteBrowseController c) async {
    if (_map == null) return;
    await _map!.clearSymbols();
    for (final r in c.routes) {
      await _map!.addSymbol(
        SymbolOptions(
          geometry: LatLng(r['originLat'], r['originLng']),
          iconImage: 'marker-15',
          iconSize: 2,
          textField: r['originLabel'] ?? '',
          textOffset: const Offset(0, 1.5),
          textSize: 12,
        ),
        {'routeId': r['id']},
      );
    }
    _map!.onSymbolTapped.add((sym) {
      final id = sym.data?['routeId'];
      final route = c.routes.firstWhereOrNull((x) => x['id'] == id);
      if (route != null) _openSheet(route);
    });
  }

  void _openSheet(Map<String, dynamic> route) {
    Get.bottomSheet(
      RouteDetailSheet(route: route),
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }
}
