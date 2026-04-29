import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/trips_controller.dart';

class RatingDialog extends StatefulWidget {
  final String tripId;
  final String otherName;

  const RatingDialog({super.key, required this.tripId, required this.otherName});

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _stars = 5;
  final _comment = TextEditingController();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Rate ${widget.otherName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _stars;
              return IconButton(
                icon: Icon(filled ? Icons.star : Icons.star_border,
                    color: Colors.amber, size: 32),
                onPressed: () => setState(() => _stars = i + 1),
              );
            }),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comment,
            maxLength: 280,
            decoration: const InputDecoration(hintText: 'Optional comment'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Skip')),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    await Get.find<TripsController>()
                        .rate(widget.tripId, _stars, _comment.text);
                    Get.back();
                    Get.snackbar('Thanks', 'Rating submitted.');
                  } catch (_) {
                    setState(() => _saving = false);
                    Get.snackbar('Error', 'Could not save rating.');
                  }
                },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
