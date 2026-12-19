import 'package:flutter/material.dart';

import '../models/attendance_record.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// The red "Today's Attendance" card. It has three states:
/// not checked in, checked in, and checked out.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    super.key,
    required this.record,
    required this.busy,
    required this.onCheckIn,
    required this.onCheckOut,
  });

  final AttendanceRecord record;
  final bool busy;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;

  static const _green = Color(0xFF34C759);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.yellow, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Attendance",
            style: TextStyle(
              color: AppColors.yellow,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatDate(DateTime.now()),
            style: const TextStyle(color: AppColors.ink, fontSize: 14),
          ),
          const SizedBox(height: 14),
          ..._body(),
        ],
      ),
    );
  }

  List<Widget> _body() {
    if (record.isCheckedOut) {
      return [
        _StatusRow(label: 'Checked In', time: record.checkIn!),
        const SizedBox(height: 10),
        _StatusRow(label: 'Checked Out', time: record.checkOut!),
        const SizedBox(height: 14),
        Text(
          'Total Hours Today',
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          formatDuration(record.total!),
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ];
    }

    if (record.isCheckedIn) {
      return [
        _StatusRow(label: 'Checked In', time: record.checkIn!),
        const SizedBox(height: 14),
        _actionButton('Check Out', onCheckOut),
      ];
    }

    return [
      const Text(
        'Status: Not Checked In',
        style: TextStyle(color: AppColors.ink, fontSize: 15),
      ),
      const SizedBox(height: 14),
      _actionButton('Check In', onCheckIn),
    ];
  }

  Widget _actionButton(String label, VoidCallback onPressed) {
    return FilledButton(
      style: AppTheme.yellowButton,
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.ink,
        ),
      )
          : Text(label),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.time});

  final String label;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AttendanceCard._green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 22),
          child: Text(
            formatTime(time),
            style: const TextStyle(color: AppColors.ink, fontSize: 14),
          ),
        ),
      ],
    );
  }
}