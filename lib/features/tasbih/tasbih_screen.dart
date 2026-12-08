import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'dua_sheet.dart';
import 'tasbih_models.dart';
import 'widgets/tasbih_ring_painter.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const _keyCount = 'qibla_tasbih_count';
  static const _keyTotal = 'qibla_tasbih_total';
  static const _keyTarget = 'qibla_tasbih_target';
  static const _keyPreset = 'qibla_tasbih_preset';

  static const List<int?> _targetOptions = [33, 99, 100, null]; // null = ∞

  int _selectedPresetIndex = 0;
  int _count = 0;
  int _totalCount = 0;
  int? _target = 33;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _count = prefs.getInt(_keyCount) ?? 0;
      _totalCount = prefs.getInt(_keyTotal) ?? 0;
      final savedTarget = prefs.getInt(_keyTarget);
      _target = savedTarget == -1 ? null : (savedTarget ?? 33);
      final savedPreset = prefs.getInt(_keyPreset) ?? 0;
      _selectedPresetIndex =
          savedPreset.clamp(0, DhikrPreset.presets.length - 1);
    });
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCount, _count);
    await prefs.setInt(_keyTotal, _totalCount);
    await prefs.setInt(_keyTarget, _target ?? -1);
    await prefs.setInt(_keyPreset, _selectedPresetIndex);
  }

  void _increment() {
    setState(() {
      if (_target != null && _count >= _target!) {
        // Start a fresh cycle smoothly after target was reached
        _count = 1;
      } else {
        _count += 1;
      }
      _totalCount += 1;
    });

    if (_target != null && _count == _target) {
      // Longer/stronger haptic sequence on target completion
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 110), () {
        HapticFeedback.vibrate();
      });
    } else {
      HapticFeedback.lightImpact();
    }

    _persistState();
  }

  void _selectTarget(int? target) {
    HapticFeedback.selectionClick();
    setState(() {
      _target = target;
      if (_target != null && _count > _target!) {
        _count = _count % _target!;
      }
    });
    _persistState();
  }

  void _selectPreset(int index) {
    if (index == _selectedPresetIndex) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPresetIndex = index;
      _count = 0;
    });
    _persistState();
  }

  Future<void> _confirmReset() async {
    final strings = AppScope.of(context).strings;
    final colors = context.qiblaColors;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.resetDialogTitle),
        content: Text(strings.resetDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              strings.cancelAction,
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(strings.confirmResetAction),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      HapticFeedback.mediumImpact();
      setState(() => _count = 0);
      _persistState();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppScope.of(context).strings;
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;
    final preset = DhikrPreset.presets[_selectedPresetIndex];

    final isTargetReached = _target != null && _count >= _target!;
    final progress = _target == null
        ? ((_count % 33) / 33.0)
        : (_count / _target!).clamp(0.0, 1.0);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        // Dhikr Preset Selector Chips
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: DhikrPreset.presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = DhikrPreset.presets[index];
              final selected = index == _selectedPresetIndex;
              return GestureDetector(
                onTap: () => _selectPreset(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutExpo,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? colors.accent : surface,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: selected ? colors.accent : colors.border,
                    ),
                  ),
                  child: Text(
                    item.transliteration,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: selected ? Colors.white : colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                  ),
                ),
              );
            },
          ),
        ).animate().fadeIn(duration: 400.ms, curve: Curves.easeOutExpo),

        const SizedBox(height: 18),

        // Selected Dhikr Display Card (Arabic rendered with local Cairo font)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutExpo,
          child: Container(
            key: ValueKey(preset.id),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                Text(
                  preset.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: AppTheme.arabicText(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  preset.transliteration,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  preset.meaning(strings),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 28),

        // Central Interactive Circular Progress Ring
        Center(
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: _increment,
            child: AnimatedScale(
              scale: _isPressed ? 0.96 : 1.0,
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOutExpo,
              child: SizedBox(
                width: 248,
                height: 248,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutExpo,
                  builder: (context, animatedProgress, child) {
                    return CustomPaint(
                      painter: TasbihRingPainter(
                        progress: animatedProgress,
                        trackColor: colors.surfaceSubtle,
                        progressColor: colors.accent,
                        isUnlimited: _target == null,
                        isComplete: isTargetReached,
                      ),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isTargetReached)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              strings.targetReachedBadge,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: colors.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        Text(
                          '$_count',
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w700,
                                  color: isTargetReached
                                      ? colors.accent
                                      : colors.textPrimary,
                                  height: 1.05,
                                ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _target == null
                              ? strings.unlimitedLabel
                              : '/ $_target',
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms, curve: Curves.easeOutExpo)
            .scale(
              begin: const Offset(0.94, 0.94),
              end: const Offset(1, 1),
              duration: 500.ms,
              curve: Curves.easeOutExpo,
            ),

        const SizedBox(height: 12),

        Center(
          child: Text(
            strings.tapToCountHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: colors.textTertiary,
                ),
          ),
        ),

        const SizedBox(height: 24),

        // Target Selector & Reset Controls
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.targetLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: _targetOptions.map((option) {
                      final selected = _target == option;
                      final label = option == null
                          ? strings.unlimitedLabel
                          : '$option';
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: GestureDetector(
                          onTap: () => _selectTarget(option),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.accent.withValues(alpha: 0.14)
                                  : colors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? colors.accent
                                    : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              label,
                              style: AppTheme.tabular(
                                Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: selected
                                          ? colors.accent
                                          : colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.totalSessionLabel,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_totalCount',
                        style: AppTheme.tabular(
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: _count > 0 ? _confirmReset : null,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(strings.resetButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.textPrimary,
                      side: BorderSide(color: colors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Daily Duas & Morning/Evening Adhkar Button
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            DailyDuaSheet.show(context);
          },
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 19,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.dailyDuaButton,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.dailyDuaSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
