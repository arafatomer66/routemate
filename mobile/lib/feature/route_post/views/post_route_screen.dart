import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../controllers/route_post_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/helpers/format.dart';
import '../../../core/widgets/loading_button.dart';
import 'pin_picker_screen.dart';

const _dhanmondi = LatLng(23.7460, 90.3760);

class PostRouteScreen extends StatelessWidget {
  const PostRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<RoutePostController>();
    c.loadVehicles();

    return Scaffold(
      appBar: AppBar(title: const Text('Post a route')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PinTile(
            label: 'Origin',
            value: Obx(() => Text(c.origin.value == null
                ? 'Tap to pick on map'
                : c.originLabel.value.isEmpty
                    ? '${c.origin.value!.latitude.toStringAsFixed(4)}, ${c.origin.value!.longitude.toStringAsFixed(4)}'
                    : c.originLabel.value)),
            onTap: () async {
              final picked = await Get.to<LatLng?>(() => PinPickerScreen(
                    initial: c.origin.value ?? _dhanmondi,
                    title: 'Pick origin',
                  ));
              if (picked != null) c.origin.value = picked;
            },
          ),
          _PinTile(
            label: 'Destination',
            value: Obx(() => Text(c.dest.value == null
                ? 'Tap to pick on map'
                : c.destLabel.value.isEmpty
                    ? '${c.dest.value!.latitude.toStringAsFixed(4)}, ${c.dest.value!.longitude.toStringAsFixed(4)}'
                    : c.destLabel.value)),
            onTap: () async {
              final picked = await Get.to<LatLng?>(() => PinPickerScreen(
                    initial: c.dest.value ?? _dhanmondi,
                    title: 'Pick destination',
                  ));
              if (picked != null) c.dest.value = picked;
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: const Icon(Icons.access_time),
            title: const Text('Departure time'),
            subtitle: Obx(() => Text(c.departAt.value == null
                ? 'Pick a time'
                : Format.dateTime(c.departAt.value!))),
            onTap: () async {
              final now = DateTime.now();
              final date = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: now,
                lastDate: now.add(const Duration(days: 60)),
              );
              if (date == null) return;
              final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 9, minute: 0),
              );
              if (time == null) return;
              c.departAt.value = DateTime(
                date.year, date.month, date.day, time.hour, time.minute,
              );
            },
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('Recurrence', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          Obx(() => Wrap(
                spacing: 8,
                children: const [
                  ('one_time', 'One-time'),
                  ('weekdays', 'Weekdays'),
                  ('weekly', 'Weekly'),
                ].map((opt) {
                  final selected = c.recurrence.value == opt.$1;
                  return ChoiceChip(
                    label: Text(opt.$2),
                    selected: selected,
                    onSelected: (_) => c.recurrence.value = opt.$1,
                  );
                }).toList(),
              )),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Seats available:'),
              const SizedBox(width: 12),
              Obx(() => DropdownButton<int>(
                    value: c.seats.value,
                    items: List.generate(7, (i) => i + 1)
                        .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                        .toList(),
                    onChanged: (v) => v == null ? null : c.seats.value = v,
                  )),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() => DropdownButtonFormField<String>(
                initialValue: c.vehicleId.value.isEmpty ? null : c.vehicleId.value,
                decoration: const InputDecoration(labelText: 'Vehicle'),
                items: c.myVehicles
                    .map((v) => DropdownMenuItem(
                          value: v['id'] as String,
                          child: Text(
                              '${v['type']} • ${v['makeModel'] ?? '—'} ${v['approved'] == true ? '✓' : '(pending)'}'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  c.vehicleId.value = v;
                  final match = c.myVehicles.firstWhere((m) => m['id'] == v);
                  c.vehicleType.value = match['type'];
                },
              )),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'AC car, no smoking, etc.',
            ),
            maxLines: 3,
            maxLength: 280,
            onChanged: (v) => c.notes.value = v,
          ),
          const SizedBox(height: 8),
          Obx(() => c.errorMessage.value.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(c.errorMessage.value,
                      style: const TextStyle(color: AppColors.danger)),
                )),
          Obx(() => LoadingButton(
                label: 'Post route',
                loading: c.isSubmitting.value,
                onPressed: () async {
                  final ok = await c.submit();
                  if (ok) {
                    Get.back(result: true);
                    Get.snackbar('Posted', 'Your route is now live.');
                  }
                },
              )),
        ],
      ),
    );
  }
}

class _PinTile extends StatelessWidget {
  final String label;
  final Widget value;
  final VoidCallback onTap;

  const _PinTile({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.location_on, color: AppColors.primary),
        title: Text(label),
        subtitle: value,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
