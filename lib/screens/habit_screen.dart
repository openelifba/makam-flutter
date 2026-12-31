import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../models/habit_task.dart';
import '../providers/habit_provider.dart';
import '../theme/makam_theme.dart';

class HabitScreen extends StatefulWidget {
  const HabitScreen({super.key});

  @override
  State<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends State<HabitScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<HabitProvider>();
      vm.fetchTasks(vm.currentDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HabitProvider>();
    final lang = context.watch<LanguageProvider>();
    final selectedDate = DateTime.tryParse(vm.currentDate) ?? DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.str(LK.tabHabits)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: MakamColors.gold),
            onPressed: () => _openTaskForm(context, vm, lang),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateStrip(vm, selectedDate),
          Expanded(
            child: vm.isLoading && vm.tasks.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: MakamColors.gold),
                  )
                : RefreshIndicator(
                    color: MakamColors.gold,
                    onRefresh: () => vm.fetchTasks(vm.currentDate),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: TimePeriod.values.map((period) {
                        final periodTasks = vm.tasks
                            .where((t) => t.timePeriod == period)
                            .toList();
                        return _buildPeriodSection(
                          context,
                          period,
                          periodTasks,
                          vm,
                          lang,
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateStrip(HabitProvider vm, DateTime selectedDate) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 3));

    return SizedBox(
      height: 74,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: 14,
        itemBuilder: (context, index) {
          final day = start.add(Duration(days: index));
          final iso = DateFormat('yyyy-MM-dd').format(day);
          final isSelected = iso == vm.currentDate;
          return GestureDetector(
            onTap: () => vm.fetchTasks(iso),
            child: Container(
              width: 52,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? MakamColors.gold : MakamColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? MakamColors.gold
                      : MakamColors.gold.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(day),
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? MakamColors.bg : MakamColors.sandDim,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? MakamColors.bg : MakamColors.sand,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSection(
    BuildContext context,
    TimePeriod period,
    List<HabitTask> tasks,
    HabitProvider vm,
    LanguageProvider lang,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MakamColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MakamColors.gold.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                lang.timePeriodName(period),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MakamColors.gold,
                ),
              ),
              const Spacer(),
              IconButton(
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.add_circle_outline,
                    size: 20, color: MakamColors.sandDim),
                onPressed: () =>
                    _openTaskForm(context, vm, lang, initialPeriod: period),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Text(
              lang.str(LK.habitNoTasks),
              style: const TextStyle(fontSize: 13, color: MakamColors.sandDim),
            )
          else
            ...tasks.map((task) => _buildTaskRow(context, task, vm, lang)),
        ],
      ),
    );
  }

  Widget _buildTaskRow(
    BuildContext context,
    HabitTask task,
    HabitProvider vm,
    LanguageProvider lang,
  ) {
    return InkWell(
      onTap: () => vm.toggleCompletion(task),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              task.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: task.isCompleted ? MakamColors.gold : MakamColors.sandDim,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      color: task.isCompleted
                          ? MakamColors.sandDim
                          : MakamColors.white,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  Text(
                    lang.durationLabel(task.duration),
                    style: const TextStyle(
                        fontSize: 12, color: MakamColors.sandDim),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              iconColor: MakamColors.sandDim,
              onSelected: (action) =>
                  _handleTaskAction(context, action, task, vm, lang),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(lang.str(LK.habitEdit))),
                PopupMenuItem(value: 'copy', child: Text(lang.str(LK.habitCopy))),
                PopupMenuItem(
                    value: 'tomorrow', child: Text(lang.str(LK.habitTomorrow))),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    lang.str(LK.habitDelete),
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleTaskAction(
    BuildContext context,
    String action,
    HabitTask task,
    HabitProvider vm,
    LanguageProvider lang,
  ) {
    switch (action) {
      case 'edit':
        _openTaskForm(context, vm, lang, existing: task);
        break;
      case 'copy':
        vm.copy(task);
        break;
      case 'tomorrow':
        vm.rescheduleToTomorrow(task);
        break;
      case 'delete':
        _confirmDelete(context, task, vm, lang);
        break;
    }
  }

  void _confirmDelete(
    BuildContext context,
    HabitTask task,
    HabitProvider vm,
    LanguageProvider lang,
  ) {
    if (task.seriesId != null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: MakamColors.surface,
          title: Text(lang.str(LK.habitDeleteRecurringTitle)),
          content: Text(lang.str(LK.habitDeleteRecurringMessage)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(lang.str(LK.habitCancel)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                vm.delete(task);
              },
              child: Text(lang.str(LK.habitDeleteOnlyThis)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                vm.deleteSeries(task.seriesId!);
              },
              child: Text(
                lang.str(LK.habitDeleteAllSeries),
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      );
    } else {
      vm.delete(task);
    }
  }

  void _openTaskForm(
    BuildContext context,
    HabitProvider vm,
    LanguageProvider lang, {
    HabitTask? existing,
    TimePeriod? initialPeriod,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var period = existing?.timePeriod ?? initialPeriod ?? TimePeriod.fajr;
    var duration = existing?.duration ?? 30;
    var repeat = existing?.repeatFrequency ?? RepeatFrequency.none;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MakamColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null
                      ? lang.str(LK.habitNewTask)
                      : lang.str(LK.habitEditTask),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: MakamColors.sand,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: lang.str(LK.habitTitleField),
                    hintText: lang.str(LK.habitTitlePlaceholder),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TimePeriod>(
                  initialValue: period,
                  decoration:
                      InputDecoration(labelText: lang.str(LK.habitPeriodField)),
                  items: TimePeriod.values
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(lang.timePeriodName(p)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => period = v);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [15, 30, 45, 60, 90, 120].map((mins) {
                    final selected = duration == mins;
                    return ChoiceChip(
                      label: Text(lang.durationLabel(mins)),
                      selected: selected,
                      selectedColor: MakamColors.gold,
                      onSelected: (_) => setModalState(() => duration = mins),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<RepeatFrequency>(
                  initialValue: repeat,
                  decoration:
                      InputDecoration(labelText: lang.str(LK.habitRepeatField)),
                  items: RepeatFrequency.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(lang.repeatLabel(r)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => repeat = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: lang.str(LK.habitNotesField),
                    hintText: lang.str(LK.habitNotesPlaceholder),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MakamColors.gold,
                    foregroundColor: MakamColors.bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final notes = notesCtrl.text.trim().isEmpty
                        ? null
                        : notesCtrl.text.trim();
                    if (existing != null) {
                      vm.update(
                        existing.copyWith(
                          title: title,
                          timePeriod: period,
                          duration: duration,
                          notes: notes,
                          repeatFrequency: repeat,
                        ),
                      );
                    } else {
                      vm.create(
                        title: title,
                        date: vm.currentDate,
                        timePeriod: period,
                        duration: duration,
                        notes: notes,
                        repeatFrequency: repeat,
                      );
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(lang.str(LK.habitSave)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
