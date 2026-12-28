import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  static const _weekdayLabels = ['2', '3', '4', '5', '6', '7', 'CN'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _frequencyType;
  late Set<int> _selectedWeekdays;
  late int _colorValue;
  late int _iconCodePoint;
  String? _reminderTime;
  String? _weekdaysError;
  bool _isSaving = false;

  bool get _isEditing => widget.habit != null;

  static const _teal = Color(0xFF0F766E);
  static const _mutedBorder = Color(0xFFDCE4E1);

  InputDecoration _inputDecoration(String hintText) => InputDecoration(
    hintText: hintText,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _mutedBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _mutedBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _teal, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
        width: 1.5,
      ),
    ),
  );

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
  );

  static const _habitColors = [
    0xFF0F766E,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFEA580C,
    0xFFE11D48,
    0xFF16A34A,
    0xFFD97706,
    0xFF4F46E5,
  ];

  static const _habitIcons = [
    Icons.task_alt,
    Icons.menu_book,
    Icons.fitness_center,
    Icons.directions_run,
    Icons.code,
    Icons.music_note,
    Icons.water_drop,
    Icons.bedtime,
    Icons.school,
    Icons.work_outline,
    Icons.restaurant,
    Icons.self_improvement,
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _descriptionController = TextEditingController(
      text: habit?.description ?? '',
    );
    _frequencyType = habit?.frequencyType ?? 'daily';
    _selectedWeekdays = {...?habit?.weekdays};
    _colorValue = habit?.colorValue ?? 0xFF0F766E;
    _iconCodePoint = habit?.iconCodePoint ?? Icons.task_alt.codePoint;
    _reminderTime = habit?.reminderTime;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _todayDate() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectReminderTime() async {
    final initialTime = _reminderTime?.split(':');
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime == null
          ? TimeOfDay.now()
          : TimeOfDay(
              hour: int.parse(initialTime[0]),
              minute: int.parse(initialTime[1]),
            ),
    );
    if (pickedTime == null || !mounted) {
      return;
    }

    setState(() {
      _reminderTime =
          '${pickedTime.hour.toString().padLeft(2, '0')}:'
          '${pickedTime.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _saveHabit() async {
    final isValid = _formKey.currentState!.validate();
    final hasValidWeekdays =
        _frequencyType != 'weekly' || _selectedWeekdays.isNotEmpty;
    setState(() {
      _weekdaysError = hasValidWeekdays
          ? null
          : 'Chọn ít nhất một ngày trong tuần';
    });
    if (!isValid || !hasValidWeekdays) {
      return;
    }

    setState(() {
      _isSaving = true;
    });
    final existingHabit = widget.habit;
    final habit = Habit(
      id: existingHabit?.id,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      frequencyType: _frequencyType,
      weekdays: _frequencyType == 'weekly'
          ? (_selectedWeekdays.toList()..sort())
          : null,
      reminderTime: _reminderTime,
      createdDate: existingHabit?.createdDate ?? _todayDate(),
      colorValue: _colorValue,
      iconCodePoint: _iconCodePoint,
    );

    try {
      final provider = context.read<HabitProvider>();
      if (existingHabit == null) {
        await provider.addHabit(habit);
      } else {
        await provider.updateHabit(habit);
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa thói quen này?'),
        content: const Text(
          'Toàn bộ lịch sử hoàn thành của thói quen cũng sẽ bị xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) {
      return;
    }

    final id = widget.habit?.id;
    if (id == null) {
      return;
    }
    await context.read<HabitProvider>().deleteHabit(id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Sửa thói quen' : 'Thói quen')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            _sectionLabel('Tên thói quen'),
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration('Tên thói quen'),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Chưa nhập tên thói quen'
                  : null,
            ),
            const SizedBox(height: 16),
            _sectionLabel('Mô tả (không bắt buộc)'),
            TextFormField(
              controller: _descriptionController,
              decoration: _inputDecoration('Mô tả (không bắt buộc)'),
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            _sectionLabel('Tần suất'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'daily', label: Text('Hằng ngày')),
                ButtonSegment(
                  value: 'weekly',
                  label: Text('Chọn ngày trong tuần'),
                ),
              ],
              selected: {_frequencyType},
              onSelectionChanged: (selection) {
                setState(() {
                  _frequencyType = selection.first;
                  _weekdaysError = null;
                });
              },
            ),
            if (_frequencyType == 'weekly') ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var index = 0; index < _weekdayLabels.length; index++)
                    _WeekdayChoice(
                      label: _weekdayLabels[index],
                      selected: _selectedWeekdays.contains(index + 1),
                      onTap: () {
                        setState(() {
                          if (_selectedWeekdays.contains(index + 1)) {
                            _selectedWeekdays.remove(index + 1);
                          } else {
                            _selectedWeekdays.add(index + 1);
                          }
                          _weekdaysError = null;
                        });
                      },
                    ),
                ],
              ),
              if (_weekdaysError != null) ...[
                const SizedBox(height: 4),
                Text(
                  _weekdaysError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 16),
            _sectionLabel('Màu sắc'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final colorValue in _habitColors)
                  _ColorChoice(
                    colorValue: colorValue,
                    selected: _colorValue == colorValue,
                    onTap: () => setState(() {
                      _colorValue = colorValue;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionLabel('Biểu tượng'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in _habitIcons)
                  _IconChoice(
                    icon: icon,
                    selected: _iconCodePoint == icon.codePoint,
                    color: Color(_colorValue),
                    onTap: () => setState(() {
                      _iconCodePoint = icon.codePoint;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionLabel('Giờ nhắc'),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _selectReminderTime,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _mutedBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_none,
                        color: Color(0xFF71807D),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_reminderTime ?? 'Không đặt giờ nhắc'),
                      ),
                      if (_reminderTime == null)
                        const Icon(Icons.access_time, color: Color(0xFF71807D))
                      else
                        IconButton(
                          tooltip: 'Xóa giờ nhắc',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setState(() {
                              _reminderTime = null;
                            });
                          },
                          icon: const Icon(Icons.close),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _saveHabit,
              style: FilledButton.styleFrom(
                backgroundColor: _teal,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Lưu'),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _confirmDelete,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Xóa thói quen'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekdayChoice extends StatelessWidget {
  const _WeekdayChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF0F766E) : Colors.white,
      shape: CircleBorder(
        side: BorderSide(
          color: selected ? const Color(0xFF0F766E) : const Color(0xFFDCE4E1),
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF53615E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: selected ? const Color(0xFF172321) : Colors.transparent,
            width: selected ? 3 : 0,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.15)
              : const Color(0xFFF1F3F3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: selected ? color : const Color(0xFF899390)),
      ),
    );
  }
}
