import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class ReportDialog extends StatefulWidget {
  final String userId;
  final String userName;

  const ReportDialog({super.key, required this.userId, required this.userName});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  String _reason = 'spam';
  final _details = TextEditingController();
  bool _saving = false;

  static const _reasons = [
    ('spam', 'Spam'),
    ('harassment', 'Harassment'),
    ('no_show', 'No-show'),
    ('fake_profile', 'Fake profile'),
    ('unsafe_driving', 'Unsafe driving'),
    ('other', 'Other'),
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Report ${widget.userName}'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ..._reasons.map((r) => RadioListTile<String>(
                value: r.$1,
                groupValue: _reason,
                title: Text(r.$2),
                onChanged: (v) => setState(() => _reason = v ?? 'spam'),
              )),
          TextField(
            controller: _details,
            maxLength: 500,
            decoration: const InputDecoration(hintText: 'Optional details'),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    await Get.find<ProfileController>().reportUser(
                      userId: widget.userId,
                      reason: _reason,
                      details: _details.text,
                    );
                    Get.back();
                    Get.snackbar('Reported', 'Thanks for letting us know.');
                  } catch (_) {
                    setState(() => _saving = false);
                    Get.snackbar('Error', 'Could not submit report.');
                  }
                },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
