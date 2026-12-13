import 'package:flutter/material.dart';

import '../utils/app_formatters.dart';

class FastingEndTimeDialog extends StatefulWidget {
  const FastingEndTimeDialog({
    super.key,
    required this.startedAt,
    DateTime? initialEndedAt,
    this.title = '마지막 식사 시간을 입력해주세요',
    this.actionLabel = '중단하기',
    this.message = '입력한 시간을 기준으로 이번 단식을 종료할게요.',
  }) : initialEndedAt = initialEndedAt ?? startedAt;

  final DateTime startedAt;
  final DateTime initialEndedAt;
  final String title;
  final String actionLabel;
  final String message;

  @override
  State<FastingEndTimeDialog> createState() => _FastingEndTimeDialogState();
}

class _FastingEndTimeDialogState extends State<FastingEndTimeDialog> {
  late DateTime _selectedDateTime;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = widget.initialEndedAt;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          Text(
            '단식 시작 ${AppFormatters.formatDateTime(widget.startedAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickDate,
                  child: Text(AppFormatters.formatDate(_selectedDateTime)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickTime,
                  child: Text(AppFormatters.formatTime(_selectedDateTime)),
                ),
              ),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.actionLabel)),
      ],
    );
  }

  void _submit() {
    final now = DateTime.now();
    if (_selectedDateTime.isAfter(now)) {
      setState(() {
        _errorText = '현재 시각보다 미래 시간은 선택할 수 없어요.';
      });
      return;
    }

    if (_selectedDateTime.isBefore(widget.startedAt)) {
      setState(() {
        _errorText = '단식 시작 시간보다 이전으로 선택할 수 없어요.';
      });
      return;
    }

    Navigator.of(context).pop(_selectedDateTime);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isAfter(now) ? now : _selectedDateTime,
      firstDate: widget.startedAt,
      lastDate: now,
      locale: const Locale('ko', 'KR'),
    );

    if (pickedDate == null || !mounted) {
      return;
    }

    setState(() {
      _errorText = null;
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (pickedTime == null || !mounted) {
      return;
    }

    setState(() {
      _errorText = null;
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }
}
