import 'package:flutter/material.dart';

import '../utils/app_formatters.dart';

class WeightInputResult {
  const WeightInputResult({required this.weightKg, required this.recordedAt});

  final double weightKg;
  final DateTime recordedAt;
}

class WeightInputDialog extends StatefulWidget {
  const WeightInputDialog({
    super.key,
    this.initialWeight,
    this.initialRecordedAt,
    this.title = '체중 입력',
    this.actionLabel = '저장',
  });

  final double? initialWeight;
  final DateTime? initialRecordedAt;
  final String title;
  final String actionLabel;

  @override
  State<WeightInputDialog> createState() => _WeightInputDialogState();
}

class _WeightInputDialogState extends State<WeightInputDialog> {
  final TextEditingController _controller = TextEditingController();
  late DateTime _selectedDateTime;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = widget.initialRecordedAt ?? DateTime.now();
    if (widget.initialWeight != null) {
      final value = widget.initialWeight!;
      _controller.text = value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : value.toStringAsFixed(1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '체중',
              suffixText: 'kg',
              hintText: '예: 54.8',
              errorText: _errorText,
            ),
            onSubmitted: (_) => _submit(),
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
    final raw = _controller.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);

    if (value == null || value <= 0 || value > 500) {
      setState(() {
        _errorText = '올바른 체중 값을 입력해주세요.';
      });
      return;
    }

    Navigator.of(
      context,
    ).pop(WeightInputResult(weightKg: value, recordedAt: _selectedDateTime));
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate == null || !mounted) {
      return;
    }

    setState(() {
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
