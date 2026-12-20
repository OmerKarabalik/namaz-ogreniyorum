import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/theme.dart';
import '../models/prayer_models.dart';
import '../providers/app_provider.dart';

class KazaTrackerScreen extends StatefulWidget {
  final VoidCallback? onSettingsTap;

  const KazaTrackerScreen({super.key, this.onSettingsTap});

  @override
  State<KazaTrackerScreen> createState() => _KazaTrackerScreenState();
}

class _KazaTrackerScreenState extends State<KazaTrackerScreen> {
  static const String _prefTotalPrefix = 'kaza_total_';
  static const String _prefDonePrefix = 'kaza_done_';
  static const String _prefDailyGoal = 'kaza_daily_goal';
  static const String _prefBirthDate = 'kaza_birth_date';
  static const String _prefPubertyAge = 'kaza_puberty_age';
  static const String _prefStartDate = 'kaza_start_date';
  static const String _prefMonthlyExempt = 'kaza_monthly_exempt';
  static const String _prefTodayCount = 'kaza_today_count';
  static const String _prefTodayDate = 'kaza_today_date';
  static const String _prefInfoShown = 'kaza_info_shown_v1';

  static const List<String> _allPrayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'witr'];

  // Per-prayer total debt & completed counts
  final Map<String, int> _totals = {for (final p in _allPrayers) p: 0};
  final Map<String, int> _done = {for (final p in _allPrayers) p: 0};

  int _dailyGoal = 3;
  int _selectedSubTab = 0; // 0: Hesapla, 1: Takip Et, 2: Hedefim
  DateTime _birthDate = DateTime(1995, 1, 1);
  int _pubertyAge = 13;
  DateTime _startDate = DateTime.now();
  int _monthlyExemptDays = 0;
  int _todayLogged = 0;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final provider = Provider.of<AppProvider>(context, listen: false);

    final birthIso = prefs.getString(_prefBirthDate);
    final startIso = prefs.getString(_prefStartDate);
    final todayStr = _dateKey(DateTime.now());
    final savedTodayDate = prefs.getString(_prefTodayDate);

    setState(() {
      for (final p in _allPrayers) {
        _totals[p] = prefs.getInt('$_prefTotalPrefix$p') ?? 0;
        _done[p] = prefs.getInt('$_prefDonePrefix$p') ?? 0;
      }
      _dailyGoal = prefs.getInt(_prefDailyGoal) ?? 3;
      _pubertyAge = prefs.getInt(_prefPubertyAge) ?? 13;
      _monthlyExemptDays = prefs.getInt(_prefMonthlyExempt) ??
          (provider.selectedGender == Gender.female ? 6 : 0);
      if (birthIso != null) {
        _birthDate = DateTime.tryParse(birthIso) ?? _birthDate;
      }
      if (startIso != null) {
        _startDate = DateTime.tryParse(startIso) ?? _startDate;
      }
      _todayLogged = (savedTodayDate == todayStr) ? (prefs.getInt(_prefTodayCount) ?? 0) : 0;
      // If user already has tracked prayers, default to "Takip Et" tab so they see daily actions right away
      final hasAny = _totals.values.any((v) => v > 0);
      if (hasAny) {
        _selectedSubTab = 1;
      }
      _loaded = true;
    });

    final infoShown = prefs.getBool(_prefInfoShown) ?? false;
    if (!infoShown) {
      await prefs.setBool(_prefInfoShown, true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showKazaGuideDialog(provider.languageCode, provider.isDarkMode);
        }
      });
    }
  }

  Future<void> _showKazaGuideDialog(String lang, bool isDark) async {
    final body = '${_t(lang, 'guide_p1')}\n\n${_t(lang, 'guide_p2')}\n\n${_t(lang, 'guide_p3')}';
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          initialChildSize: 0.56,
          maxChildSize: 0.85,
          minChildSize: 0.38,
          expand: false,
          builder: (_, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _t(lang, 'guide_title'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.65,
                    color: isDark ? Colors.white.withValues(alpha: 0.88) : const Color(0xFF34453E),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkEmerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      _t(lang, 'guide_btn'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    for (final p in _allPrayers) {
      await prefs.setInt('$_prefTotalPrefix$p', _totals[p] ?? 0);
      await prefs.setInt('$_prefDonePrefix$p', _done[p] ?? 0);
    }
    await prefs.setInt(_prefDailyGoal, _dailyGoal);
    await prefs.setInt(_prefPubertyAge, _pubertyAge);
    await prefs.setInt(_prefMonthlyExempt, _monthlyExemptDays);
    await prefs.setString(_prefBirthDate, _birthDate.toIso8601String());
    await prefs.setString(_prefStartDate, _startDate.toIso8601String());
    await prefs.setString(_prefTodayDate, _dateKey(DateTime.now()));
    await prefs.setInt(_prefTodayCount, _todayLogged);
  }

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  List<String> _activePrayers(Mezhep mezhep) {
    if (mezhep == Mezhep.hanafi) {
      return _allPrayers;
    }
    return ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  }

  int _totalDebt(Mezhep mezhep) {
    return _activePrayers(mezhep).fold(0, (sum, p) => sum + (_totals[p] ?? 0));
  }

  int _totalCompleted(Mezhep mezhep) {
    return _activePrayers(mezhep).fold(0, (sum, p) {
      final t = _totals[p] ?? 0;
      final d = _done[p] ?? 0;
      return sum + math.min(d, t);
    });
  }

  int _totalRemaining(Mezhep mezhep) {
    return math.max(0, _totalDebt(mezhep) - _totalCompleted(mezhep));
  }

  int _remainingFor(String p) {
    return math.max(0, (_totals[p] ?? 0) - (_done[p] ?? 0));
  }

  String _formatNumber(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromRight = s.length - i;
      if (i > 0 && posFromRight % 3 == 0) {
        buf.write('.');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm.${d.year}';
  }

  void _calculateAndApply(Mezhep mezhep, String lang) {
    final pubertyDate = DateTime(
      _birthDate.year + _pubertyAge,
      _birthDate.month,
      _birthDate.day,
    );
    if (!_startDate.isAfter(pubertyDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t(lang, 'invalid_dates')),
          backgroundColor: AppColors.emeraldGreen,
        ),
      );
      return;
    }

    int missedDays = _startDate.difference(pubertyDate).inDays;
    if (_monthlyExemptDays > 0) {
      final months = missedDays / 30.4375;
      final exemptTotal = (months * _monthlyExemptDays).round();
      missedDays = math.max(0, missedDays - exemptTotal);
    }

    setState(() {
      for (final p in _allPrayers) {
        _totals[p] = missedDays;
        _done[p] = 0;
      }
      _selectedSubTab = 1;
    });
    _saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_t(lang, 'calculated_msg').replaceAll('{days}', _formatNumber(missedDays))),
        backgroundColor: AppColors.darkEmerald,
      ),
    );
  }

  void _logOnePrayer(String p, int delta, Mezhep mezhep) {
    final total = _totals[p] ?? 0;
    final currentDone = _done[p] ?? 0;
    final nextDone = (currentDone + delta).clamp(0, total);
    if (nextDone == currentDone) return;

    setState(() {
      _done[p] = nextDone;
      _todayLogged = math.max(0, _todayLogged + (nextDone - currentDone));
    });
    _saveData();
  }

  void _logFullDay(Mezhep mezhep, String lang) {
    final prayers = _activePrayers(mezhep);
    int loggedNow = 0;
    setState(() {
      for (final p in prayers) {
        final total = _totals[p] ?? 0;
        final currentDone = _done[p] ?? 0;
        if (currentDone < total) {
          _done[p] = currentDone + 1;
          loggedNow++;
        }
      }
      _todayLogged += loggedNow;
    });
    _saveData();
    if (loggedNow > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(_t(lang, 'full_day_logged')),
          backgroundColor: AppColors.darkEmerald,
        ),
      );
    }
  }

  Future<void> _showManualEditDialog(Mezhep mezhep, String lang, bool isDark) async {
    final prayers = _activePrayers(mezhep);
    final controllers = {
      for (final p in prayers)
        p: TextEditingController(text: _remainingFor(p).toString()),
    };

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          _t(lang, 'manual_edit_title'),
          style: TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: prayers.map((p) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        _prayerName(p, lang),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.darkEmerald,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: controllers[p],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t(lang, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkEmerald,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() {
                for (final p in prayers) {
                  final val = int.tryParse(controllers[p]!.text.trim()) ?? _remainingFor(p);
                  final clamped = math.max(0, val);
                  // Keep existing completed count, set total = done + remaining
                  final doneCount = _done[p] ?? 0;
                  _totals[p] = doneCount + clamped;
                }
              });
              _saveData();
              Navigator.pop(ctx);
            },
            child: Text(_t(lang, 'save')),
          ),
        ],
      ),
    );
    for (final c in controllers.values) {
      c.dispose();
    }
  }

  Future<void> _showGoalPicker(String lang, bool isDark) async {
    const options = [1, 2, 3, 5, 6, 10, 12, 15, 20, 30];
    await showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _t(lang, 'set_goal'),
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: options.map((g) {
                final selected = g == _dailyGoal;
                return ChoiceChip(
                  label: Text('$g ${_t(lang, 'prayer_unit')}'),
                  selected: selected,
                  selectedColor: AppColors.darkEmerald,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                  ),
                  onSelected: (_) {
                    setState(() => _dailyGoal = g);
                    _saveData();
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isBirth}) async {
    final initial = isBirth ? _birthDate : _startDate;
    final first = DateTime(1930);
    final last = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(last) ? last : (initial.isBefore(first) ? first : initial),
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      setState(() {
        if (isBirth) {
          _birthDate = picked;
        } else {
          _startDate = picked;
        }
      });
      _saveData();
    }
  }

  Future<void> _pickPubertyAge(String lang, bool isDark) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _t(lang, 'puberty_age'),
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(9, (i) => i + 9).map((age) {
                final selected = age == _pubertyAge;
                return ChoiceChip(
                  label: Text('$age ${_t(lang, 'age_unit')}'),
                  selected: selected,
                  selectedColor: AppColors.darkEmerald,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                  ),
                  onSelected: (_) {
                    setState(() => _pubertyAge = age);
                    _saveData();
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final lang = provider.languageCode;
    final mezhep = provider.selectedMezhep;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 360;
    final isLarge = screenWidth >= 410;
    final hPad = isCompact ? 12.0 : (isLarge ? 20.0 : 15.0);

    final activePrayers = _activePrayers(mezhep);
    final totalDebt = _totalDebt(mezhep);
    final completed = _totalCompleted(mezhep);
    final remaining = _totalRemaining(mezhep);
    final progress = totalDebt > 0 ? (completed / totalDebt).clamp(0.0, 1.0) : 0.0;
    final percentInt = (progress * 100).round();

    final daysLeft = _dailyGoal > 0 ? (remaining / _dailyGoal).ceil() : 0;
    final estimatedEnd = DateTime.now().add(Duration(days: daysLeft));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFFAF4E1),
      body: Stack(
        children: [
          // Top misty pastel mosque landscape background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: isCompact ? 245 : 275,
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/kaza_cami_bg.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                AppColors.darkBg.withValues(alpha: 0.58),
                                AppColors.darkBg.withValues(alpha: 0.85),
                                AppColors.darkBg,
                              ]
                            : [
                                const Color(0xFFFAF4E1).withValues(alpha: 0.42),
                                const Color(0xFFFAF4E1).withValues(alpha: 0.18),
                                const Color(0xFFFAF4E1).withValues(alpha: 0.92),
                                const Color(0xFFFAF4E1),
                              ],
                        stops: isDark ? const [0.0, 0.7, 1.0] : const [0.0, 0.38, 0.84, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom subtle mosque echo
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 90,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.08 : 0.18,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    'assets/images/kaza_cami_bg.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 24),
                    children: [
                      // 1. Header Row
                      Row(
                        children: [
                          _circleHeaderBtn(
                            icon: Icons.edit_note_rounded,
                            isDark: isDark,
                            isCompact: isCompact,
                            tooltip: _t(lang, 'manual_edit_title'),
                            onTap: () => _showManualEditDialog(mezhep, lang, isDark),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _t(lang, 'page_title'),
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: isCompact ? 20 : (isLarge ? 24 : 22),
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : AppColors.darkEmerald,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 1,
                                      color: AppColors.premiumGold.withValues(alpha: 0.7),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Icon(
                                        Icons.auto_awesome,
                                        size: 11,
                                        color: AppColors.premiumGold,
                                      ),
                                    ),
                                    Container(
                                      width: 24,
                                      height: 1,
                                      color: AppColors.premiumGold.withValues(alpha: 0.7),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _t(lang, 'page_subtitle'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    fontStyle: FontStyle.italic,
                                    fontSize: isCompact ? 11.5 : 12.5,
                                    color: isDark ? Colors.white70 : AppColors.darkEmerald.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _circleHeaderBtn(
                            icon: Icons.settings_rounded,
                            isDark: isDark,
                            isCompact: isCompact,
                            tooltip: provider.translate('tab_settings'),
                            onTap: widget.onSettingsTap ?? () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 2. Main Summary Card (% Ring + Toplam + Tamamlanan + Kalan)
                      Container(
                        padding: EdgeInsets.all(isCompact ? 12 : 16),
                        decoration: _cardDecoration(isDark),
                        child: Row(
                          children: [
                            // Left Circular Progress Ring
                            SizedBox(
                              width: isCompact ? 92 : (isLarge ? 112 : 102),
                              height: isCompact ? 92 : (isLarge ? 112 : 102),
                              child: CustomPaint(
                                painter: _RingProgressPainter(
                                  progress: progress,
                                  trackColor: isDark
                                      ? Colors.white.withValues(alpha: 0.12)
                                      : const Color(0xFFE7DFCA),
                                  progressColor: AppColors.darkEmerald,
                                  strokeWidth: isCompact ? 9 : 10.5,
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '%$percentInt',
                                        style: TextStyle(
                                          fontSize: isCompact ? 20 : 23,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? Colors.white : AppColors.darkEmerald,
                                        ),
                                      ),
                                      Text(
                                        _t(lang, 'completed_label'),
                                        style: TextStyle(
                                          fontSize: isCompact ? 10 : 11,
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? Colors.white60 : const Color(0xFF53635C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: isCompact ? 12 : 16),
                            // Right Stats
                            Expanded(
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _statColumn(
                                          icon: Icons.mosque_rounded,
                                          label: _t(lang, 'total_debt'),
                                          value: _formatNumber(totalDebt),
                                          unit: _t(lang, 'prayer_unit'),
                                          isDark: isDark,
                                          isCompact: isCompact,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _statColumn(
                                          icon: Icons.check_circle_rounded,
                                          label: _t(lang, 'completed_label'),
                                          value: _formatNumber(completed),
                                          unit: _t(lang, 'prayer_unit'),
                                          isDark: isDark,
                                          isCompact: isCompact,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.07)
                                          : const Color(0xFFEBE8D6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.balance_rounded,
                                          size: 15,
                                          color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: RichText(
                                              text: TextSpan(
                                                style: TextStyle(
                                                  fontSize: isCompact ? 11.5 : 12.5,
                                                  color: isDark ? Colors.white70 : const Color(0xFF43534C),
                                                ),
                                                children: [
                                                  TextSpan(text: '${_t(lang, 'remaining_debt')}  '),
                                                  TextSpan(
                                                    text: _formatNumber(remaining),
                                                    style: TextStyle(
                                                      fontSize: isCompact ? 13.5 : 14.5,
                                                      fontWeight: FontWeight.w800,
                                                      color: isDark ? Colors.white : AppColors.darkEmerald,
                                                    ),
                                                  ),
                                                  TextSpan(text: ' ${_t(lang, 'prayer_unit')}'),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 3. Detaylı Dağılım Card (with overlapping emerald pill header)
                      _sectionCardWithHeader(
                        title: _t(lang, 'detailed_breakdown'),
                        isDark: isDark,
                        isCompact: isCompact,
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: activePrayers.map((p) {
                                final rem = _remainingFor(p);
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _selectedSubTab = 1);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 3),
                                      child: Column(
                                        children: [
                                          ClipOval(
                                            child: SizedBox(
                                              width: isCompact ? 38 : 44,
                                              height: isCompact ? 38 : 44,
                                              child: Image.asset(
                                                _prayerAsset(p),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              _prayerName(p, lang),
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: isCompact ? 10.5 : 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: isDark ? Colors.white : AppColors.darkEmerald,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              _formatNumber(rem),
                                              style: TextStyle(
                                                fontSize: isCompact ? 12 : 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            _t(lang, 'remaining_short'),
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              color: isDark ? Colors.white54 : const Color(0xFF6B7771),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Tahmini Bitiş Tarihi + Hedef Belirle Card
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 12 : 16,
                          vertical: isCompact ? 12 : 14,
                        ),
                        decoration: _cardDecoration(isDark),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              size: isCompact ? 34 : 40,
                              color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                            ),
                            SizedBox(width: isCompact ? 10 : 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _t(lang, 'estimated_end'),
                                    style: TextStyle(
                                      fontSize: isCompact ? 11 : 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.white70 : const Color(0xFF4A5A53),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      remaining == 0
                                          ? _t(lang, 'no_debt_done')
                                          : _formatDate(estimatedEnd),
                                      style: TextStyle(
                                        fontSize: isCompact ? 16 : 18,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : AppColors.darkEmerald,
                                      ),
                                    ),
                                  ),
                                  if (remaining > 0)
                                    Text(
                                      _t(lang, 'if_daily_goal').replaceAll('{n}', '$_dailyGoal'),
                                      style: TextStyle(
                                        fontSize: isCompact ? 10.5 : 11.5,
                                        color: isDark ? Colors.white60 : const Color(0xFF5D6C65),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _showGoalPicker(lang, isDark),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : const Color(0xFFEAECE0),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.emeraldGreen.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.emeraldGreen.withValues(alpha: 0.35)
                                            : const Color(0xFFD6E4D1),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.track_changes_rounded,
                                            size: 14,
                                            color: isDark ? Colors.white : AppColors.darkEmerald,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _t(lang, 'set_goal'),
                                            style: TextStyle(
                                              fontSize: isCompact ? 11 : 12,
                                              fontWeight: FontWeight.w700,
                                              color: isDark ? Colors.white : AppColors.darkEmerald,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${_t(lang, 'daily_short')}: $_dailyGoal ${_t(lang, 'prayer_unit')}',
                                            style: TextStyle(
                                              fontSize: isCompact ? 10.5 : 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: isDark ? Colors.white70 : AppColors.darkEmerald,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 16,
                                            color: isDark ? Colors.white70 : AppColors.darkEmerald,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Top-accessible "Kaza Namazı Nasıl Hesaplanır?" Info Button
                      Center(
                        child: TextButton.icon(
                          onPressed: () => _showKazaGuideDialog(lang, isDark),
                          icon: Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                          ),
                          label: Text(
                            _t(lang, 'guide_title'),
                            style: TextStyle(
                              fontSize: isCompact ? 12 : 12.8,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.darkSurface
                                : const Color(0xFFFFFCF3).withValues(alpha: 0.94),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: AppColors.emeraldGreen.withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Sub-Tab Switcher (Hesapla | Takip Et | Hedefim)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.champagneGold.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            _subTabButton(
                              index: 0,
                              icon: Icons.calculate_rounded,
                              label: _t(lang, 'tab_calculate'),
                              isDark: isDark,
                              isCompact: isCompact,
                            ),
                            _subTabButton(
                              index: 1,
                              icon: Icons.bar_chart_rounded,
                              label: _t(lang, 'tab_track'),
                              isDark: isDark,
                              isCompact: isCompact,
                            ),
                            _subTabButton(
                              index: 2,
                              icon: Icons.star_rounded,
                              label: _t(lang, 'tab_goal'),
                              isDark: isDark,
                              isCompact: isCompact,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 6. Active Sub-Tab Body
                      if (_selectedSubTab == 0)
                        _buildCalculateSection(mezhep, lang, isDark, isCompact)
                      else if (_selectedSubTab == 1)
                        _buildTrackSection(mezhep, lang, isDark, isCompact)
                      else
                        _buildGoalSection(mezhep, lang, isDark, isCompact, remaining),

                      const SizedBox(height: 14),

                      // 7. Fiqh Disclaimer
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 12 : 16,
                          vertical: isCompact ? 11 : 13,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFEEEFE0),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.emeraldGreen.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: AppColors.darkEmerald,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'i',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _t(lang, 'fiqh_disclaimer'),
                                style: TextStyle(
                                  fontSize: isCompact ? 11 : 11.8,
                                  height: 1.35,
                                  color: isDark ? Colors.white70 : AppColors.darkEmerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculateSection(Mezhep mezhep, String lang, bool isDark, bool isCompact) {
    return _sectionCardWithHeader(
      title: _t(lang, 'calc_card_title'),
      isDark: isDark,
      isCompact: isCompact,
      child: Column(
        children: [
          _calcRow(
            icon: Icons.calendar_month_rounded,
            label: _t(lang, 'birth_date'),
            value: _formatDate(_birthDate),
            isDark: isDark,
            isCompact: isCompact,
            onTap: () => _pickDate(isBirth: true),
          ),
          _calcRow(
            icon: Icons.person_outline_rounded,
            label: _t(lang, 'puberty_age'),
            value: '$_pubertyAge ${_t(lang, 'age_unit')}',
            isDark: isDark,
            isCompact: isCompact,
            onTap: () => _pickPubertyAge(lang, isDark),
          ),
          _calcRow(
            icon: Icons.mosque_outlined,
            label: _t(lang, 'prayer_start_date'),
            value: _formatDate(_startDate),
            isDark: isDark,
            isCompact: isCompact,
            onTap: () => _pickDate(isBirth: false),
          ),
          _calcRow(
            icon: Icons.event_busy_rounded,
            label: _t(lang, 'monthly_exempt'),
            value: '$_monthlyExemptDays ${_t(lang, 'day_unit')}',
            isDark: isDark,
            isCompact: isCompact,
            onTap: () => _pickExemptDays(lang, isDark),
            onInfoTap: () => _showKazaGuideDialog(lang, isDark),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _calculateAndApply(mezhep, lang),
              icon: const Icon(Icons.calculate_rounded, size: 20),
              label: Text(
                _t(lang, 'tab_calculate'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkEmerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickExemptDays(String lang, bool isDark) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _t(lang, 'monthly_exempt'),
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: List.generate(11, (i) => i).map((days) {
                final selected = days == _monthlyExemptDays;
                return ChoiceChip(
                  label: Text('$days ${_t(lang, 'day_unit')}'),
                  selected: selected,
                  selectedColor: AppColors.darkEmerald,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                  ),
                  onSelected: (_) {
                    setState(() => _monthlyExemptDays = days);
                    _saveData();
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackSection(Mezhep mezhep, String lang, bool isDark, bool isCompact) {
    final prayers = _activePrayers(mezhep);
    return _sectionCardWithHeader(
      title: _t(lang, 'tab_track'),
      isDark: isDark,
      isCompact: isCompact,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _totalRemaining(mezhep) > 0 ? () => _logFullDay(mezhep, lang) : null,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _t(lang, 'log_full_day').replaceAll('{n}', '${prayers.length}'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkEmerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _showManualEditDialog(mezhep, lang, isDark),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: Text(_t(lang, 'edit_short')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                  side: BorderSide(color: AppColors.emeraldGreen.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...prayers.map((p) {
            final rem = _remainingFor(p);
            final done = _done[p] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 10 : 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF6F2E4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: isCompact ? 40 : 46,
                      height: isCompact ? 40 : 46,
                      child: Image.asset(
                        _prayerAsset(p),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _prayerName(p, lang),
                          style: TextStyle(
                            fontSize: isCompact ? 14 : 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.darkEmerald,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.09)
                                    : const Color(0xFFEBE4CE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: _formatNumber(rem),
                                      style: TextStyle(
                                        fontSize: isCompact ? 12.5 : 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' ${_t(lang, 'remaining_short')}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white60 : const Color(0xFF53635C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldGreen.withValues(alpha: isDark ? 0.22 : 0.13),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 12,
                                    color: isDark ? AppColors.premiumGold : AppColors.emeraldGreen,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatNumber(done),
                                    style: TextStyle(
                                      fontSize: isCompact ? 12 : 13,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : AppColors.emeraldGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: done > 0 ? () => _logOnePrayer(p, -1, mezhep) : null,
                      customBorder: const CircleBorder(),
                      splashColor: const Color(0xFFD9383A).withValues(alpha: 0.28),
                      highlightColor: const Color(0xFFD9383A).withValues(alpha: 0.14),
                      child: Ink(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done > 0
                              ? const Color(0xFFD9383A).withValues(alpha: 0.1)
                              : Colors.transparent,
                          border: Border.all(
                            color: done > 0
                                ? const Color(0xFFD9383A)
                                : const Color(0xFFD9383A).withValues(alpha: 0.35),
                            width: 1.8,
                          ),
                        ),
                        child: Icon(
                          Icons.remove_rounded,
                          size: 18,
                          color: done > 0
                              ? const Color(0xFFD9383A)
                              : const Color(0xFFD9383A).withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: rem > 0 ? () => _logOnePrayer(p, 1, mezhep) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                      elevation: 1,
                    ),
                    child: const Text('+1', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGoalSection(Mezhep mezhep, String lang, bool isDark, bool isCompact, int remaining) {
    final todayRatio = _dailyGoal > 0 ? (_todayLogged / _dailyGoal).clamp(0.0, 1.0) : 0.0;
    final presets = [1, 3, _activePrayers(mezhep).length, _activePrayers(mezhep).length * 2];

    return _sectionCardWithHeader(
      title: _t(lang, 'tab_goal'),
      isDark: isDark,
      isCompact: isCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _t(lang, 'today_progress'),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.darkEmerald,
                ),
              ),
              Text(
                '$_todayLogged / $_dailyGoal ${_t(lang, 'prayer_unit')}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.premiumGold : AppColors.emeraldGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: todayRatio,
              minHeight: 10,
              backgroundColor: isDark ? Colors.white12 : const Color(0xFFE7DFCA),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.darkEmerald),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _t(lang, 'quick_goals'),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : const Color(0xFF4A5A53),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.toSet().map((g) {
              final selected = g == _dailyGoal;
              return ChoiceChip(
                label: Text('$g ${_t(lang, 'prayer_unit')}'),
                selected: selected,
                selectedColor: AppColors.darkEmerald,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                ),
                onSelected: (_) {
                  setState(() => _dailyGoal = g);
                  _saveData();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF3EFE1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.premiumGold,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    remaining == 0
                        ? _t(lang, 'no_debt_done')
                        : _t(lang, 'goal_tip').replaceAll('{n}', '$_dailyGoal'),
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isDark ? Colors.white70 : AppColors.darkEmerald,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleHeaderBtn({
    required IconData icon,
    required bool isDark,
    required bool isCompact,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: isCompact ? 38 : 42,
          height: isCompact ? 38 : 42,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.07),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Icon(
            icon,
            size: isCompact ? 20 : 22,
            color: isDark ? Colors.white : AppColors.darkEmerald,
          ),
        ),
      ),
    );
  }

  Widget _statColumn({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required bool isDark,
    required bool isCompact,
  }) {
    return Column(
      children: [
        Icon(icon, size: 22, color: isDark ? AppColors.premiumGold : AppColors.darkEmerald),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: isCompact ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : const Color(0xFF4F5E57),
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: isCompact ? 16 : 19,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.darkEmerald,
            ),
          ),
        ),
        Text(
          unit,
          style: TextStyle(
            fontSize: 10.5,
            color: isDark ? Colors.white54 : const Color(0xFF5D6C65),
          ),
        ),
      ],
    );
  }

  Widget _sectionCardWithHeader({
    required String title,
    required bool isDark,
    required bool isCompact,
    required Widget child,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 14),
          padding: EdgeInsets.fromLTRB(
            isCompact ? 12 : 16,
            24,
            isCompact ? 12 : 16,
            isCompact ? 12 : 16,
          ),
          decoration: _cardDecoration(isDark),
          child: child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.darkEmerald,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.premiumGold.withValues(alpha: 0.65), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: isCompact ? 13 : 14.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _subTabButton({
    required int index,
    required IconData icon,
    required String label,
    required bool isDark,
    required bool isCompact,
  }) {
    final selected = _selectedSubTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSubTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(vertical: isCompact ? 8 : 10, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.darkEmerald : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isCompact ? 11.5 : 12.5,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.darkEmerald),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _calcRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    required bool isCompact,
    required VoidCallback onTap,
    VoidCallback? onInfoTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isDark ? AppColors.premiumGold : AppColors.darkEmerald),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: isCompact ? 12.5 : 13.5,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : const Color(0xFF34453E),
                      ),
                    ),
                  ),
                  if (onInfoTap != null) ...[
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: onInfoTap,
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: isDark ? AppColors.premiumGold : AppColors.emeraldGreen,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: isCompact ? 12.5 : 13.5,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF3).withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: AppColors.champagneGold.withValues(alpha: 0.35),
      ),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  String _prayerAsset(String p) {
    switch (p) {
      case 'fajr': return 'assets/images/kaza_sabah.png';
      case 'dhuhr': return 'assets/images/kaza_ogle.png';
      case 'asr': return 'assets/images/kaza_ikindi.png';
      case 'maghrib': return 'assets/images/kaza_aksam.png';
      case 'isha': return 'assets/images/kaza_yatsi.png';
      case 'witr': return 'assets/images/kaza_vitir.png';
      default: return 'assets/images/kaza_sabah.png';
    }
  }

  String _prayerName(String p, String lang) {
    const map = {
      'fajr': {
        'tr': 'Sabah', 'en': 'Fajr', 'de': 'Fadschr', 'fr': 'Fajr',
        'es': 'Fajr', 'id': 'Subuh', 'it': 'Fajr', 'ru': 'Фаджр', 'ur': 'فجر',
      },
      'dhuhr': {
        'tr': 'Öğle', 'en': 'Dhuhr', 'de': 'Zuhr', 'fr': 'Dhuhr',
        'es': 'Dhuhr', 'id': 'Dzuhur', 'it': 'Dhuhr', 'ru': 'Зухр', 'ur': 'ظہر',
      },
      'asr': {
        'tr': 'İkindi', 'en': 'Asr', 'de': 'Asr', 'fr': 'Asr',
        'es': 'Asr', 'id': 'Ashar', 'it': 'Asr', 'ru': 'Аср', 'ur': 'عصر',
      },
      'maghrib': {
        'tr': 'Akşam', 'en': 'Maghrib', 'de': 'Maghrib', 'fr': 'Maghrib',
        'es': 'Maghrib', 'id': 'Maghrib', 'it': 'Maghrib', 'ru': 'Магриб', 'ur': 'مغرب',
      },
      'isha': {
        'tr': 'Yatsı', 'en': 'Isha', 'de': 'Ischa', 'fr': 'Isha',
        'es': 'Isha', 'id': 'Isya', 'it': 'Isha', 'ru': 'Иша', 'ur': 'عشاء',
      },
      'witr': {
        'tr': 'Vitir', 'en': 'Witr', 'de': 'Witr', 'fr': 'Witr',
        'es': 'Witr', 'id': 'Witir', 'it': 'Witr', 'ru': 'Витр', 'ur': 'وتر',
      },
    };
    return map[p]?[lang] ?? map[p]?['en'] ?? p;
  }

  String _t(String lang, String key) {
    const strings = {
      'tr': {
        'page_title': 'Kaza Namazı Takibi',
        'page_subtitle': 'Unutulan namazlarını telafi et...',
        'completed_label': 'Tamamlanan',
        'total_debt': 'Toplam Kaza Borcu',
        'remaining_debt': 'Kalan Borç',
        'remaining_short': 'Kalan',
        'prayer_unit': 'Namaz',
        'detailed_breakdown': 'Detaylı Dağılım',
        'estimated_end': 'Tahmini Bitiş Tarihi',
        'no_debt_done': 'Kaza borcunuz bulunmuyor',
        'if_daily_goal': 'Günde {n} namaz kılarsan',
        'set_goal': 'Hedef Belirle',
        'daily_short': 'Günlük',
        'tab_calculate': 'Hesapla',
        'tab_track': 'Takip Et',
        'tab_goal': 'Hedefim',
        'calc_card_title': 'Kaza Namazı Hesaplama',
        'birth_date': 'Doğum Tarihiniz',
        'puberty_age': 'Ergenlik Çağı (Tahmini)',
        'prayer_start_date': 'Düzenli Namaza Başlama',
        'monthly_exempt': 'Aylık Özel Gün (İsteğe Bağlı)',
        'age_unit': 'Yaş',
        'day_unit': 'Gün',
        'invalid_dates': 'Namaza başlama tarihi ergenlik tarihinden sonra olmalıdır.',
        'calculated_msg': '{days} günlük kaza namazı hesaplandı ve kaydedildi.',
        'log_full_day': '1 Tam Gün Kaza Düş (+{n})',
        'full_day_logged': '1 tam günlük kaza namazı düşüldü. Allah kabul etsin!',
        'edit_short': 'Düzenle',
        'manual_edit_title': 'Kalan Kaza Borçlarını Düzenle',
        'cancel': 'İptal',
        'save': 'Kaydet',
        'today_progress': 'Bugün Kılınan Kaza',
        'quick_goals': 'Hızlı Günlük Hedef Seçimi',
        'goal_tip': 'Her farz namazın ardından 1 kaza kılmak düzenli ilerlemeni sağlar (Hedef: günde {n} namaz).',
        'fiqh_disclaimer': 'Hesaplama, mezhep esaslarına göre tahmini olarak yapılmaktadır. Kesin bilgi için bir din âlimine danışınız.',
        'guide_title': 'Kaza Namazı Nasıl Hesaplanır?',
        'guide_p1': 'Doğum tarihiniz, tahmini ergenlik yaşınız ve düzenli namaza başlama tarihinize göre geçmiş kaza borcunuz hesaplanır.',
        'guide_p2': 'Aylık Özel Gün (Kadınlar İçin): Kadınların hayız (âdet) dönemindeki namazları kaza etmeleri gerekmediği için her ay seçilen gün sayısı kadar borçtan düşülür. Erkekler için 0 Gün bırakılır.',
        'guide_p3': 'Mevcut borcunuzu zaten biliyorsanız Düzenle butonuyla doğrudan girebilir, kıldıkça +1 veya 1 Tam Gün Kaza Düş ile takip edebilirsiniz.',
        'guide_btn': 'Anladım',
      },
      'en': {
        'page_title': 'Missed Prayers Tracker',
        'page_subtitle': 'Make up your missed prayers...',
        'completed_label': 'Completed',
        'total_debt': 'Total Missed Debt',
        'remaining_debt': 'Remaining',
        'remaining_short': 'Left',
        'prayer_unit': 'Prayers',
        'detailed_breakdown': 'Detailed Breakdown',
        'estimated_end': 'Estimated Completion',
        'no_debt_done': 'No missed prayers remaining',
        'if_daily_goal': 'If you pray {n} per day',
        'set_goal': 'Set Goal',
        'daily_short': 'Daily',
        'tab_calculate': 'Calculate',
        'tab_track': 'Track',
        'tab_goal': 'My Goal',
        'calc_card_title': 'Missed Prayer Calculator',
        'birth_date': 'Your Birth Date',
        'puberty_age': 'Age of Maturity (Est.)',
        'prayer_start_date': 'Started Praying Regularly',
        'monthly_exempt': 'Monthly Exempt Days (Optional)',
        'age_unit': 'Yrs',
        'day_unit': 'Days',
        'invalid_dates': 'Start date must be after the age of maturity.',
        'calculated_msg': '{days} days of missed prayers calculated and saved.',
        'log_full_day': 'Log 1 Full Day (+{n})',
        'full_day_logged': '1 full day of missed prayers logged. May Allah accept!',
        'edit_short': 'Edit',
        'manual_edit_title': 'Edit Remaining Missed Prayers',
        'cancel': 'Cancel',
        'save': 'Save',
        'today_progress': 'Logged Today',
        'quick_goals': 'Quick Daily Goal Presets',
        'goal_tip': 'Praying 1 missed prayer after each daily prayer helps you stay consistent (Goal: {n}/day).',
        'fiqh_disclaimer': 'Calculations are estimated according to your school of jurisprudence. Consult a scholar for exact rulings.',
        'guide_title': 'How Kaza Tracking Works',
        'guide_p1': 'Your missed prayer debt is estimated from your birth date, age of maturity, and when you started praying regularly.',
        'guide_p2': 'Monthly Exempt Days (For Women): Women do not make up prayers missed during menstruation, so this average number of days per month is deducted automatically. Leave at 0 Days for men.',
        'guide_p3': 'If you already know your exact debt, tap Edit to enter it manually, then log prayers with +1 or Log 1 Full Day.',
        'guide_btn': 'Got It',
      },
      'de': {
        'page_title': 'Nachholgebete-Tracker',
        'page_subtitle': 'Hole versäumte Gebete nach...',
        'completed_label': 'Erledigt',
        'total_debt': 'Gesamtschuld',
        'remaining_debt': 'Verbleibend',
        'remaining_short': 'Offen',
        'prayer_unit': 'Gebete',
        'detailed_breakdown': 'Detaillierte Übersicht',
        'estimated_end': 'Geschätztes Ende',
        'no_debt_done': 'Keine offenen Nachholgebete',
        'if_daily_goal': 'Bei {n} Gebeten täglich',
        'set_goal': 'Ziel setzen',
        'daily_short': 'Täglich',
        'tab_calculate': 'Berechnen',
        'tab_track': 'Verfolgen',
        'tab_goal': 'Mein Ziel',
        'calc_card_title': 'Nachholgebete berechnen',
        'birth_date': 'Geburtsdatum',
        'puberty_age': 'Reifealter (geschätzt)',
        'prayer_start_date': 'Beginn regelmäßigen Betens',
        'monthly_exempt': 'Monatliche Befreiung (Optional)',
        'age_unit': 'Jahre',
        'day_unit': 'Tage',
        'invalid_dates': 'Das Startdatum muss nach dem Reifealter liegen.',
        'calculated_msg': '{days} Tage Nachholgebete berechnet und gespeichert.',
        'log_full_day': '1 ganzen Tag abhaken (+{n})',
        'full_day_logged': '1 ganzer Tag Nachholgebete eingetragen!',
        'edit_short': 'Bearbeiten',
        'manual_edit_title': 'Offene Gebete bearbeiten',
        'cancel': 'Abbrechen',
        'save': 'Speichern',
        'today_progress': 'Heute nachgeholt',
        'quick_goals': 'Schnelle Tagesziele',
        'goal_tip': 'Nach jedem Pflichtgebet 1 Nachholgebet zu beten hilft dranzubleiben (Ziel: {n}/Tag).',
        'fiqh_disclaimer': 'Die Berechnung ist eine Schätzung nach Ihrer Rechtsschule. Fragen Sie bei Bedarf einen Gelehrten.',
      },
      'fr': {
        'page_title': 'Suivi des Prières (Qada)',
        'page_subtitle': 'Rattrapez vos prières manquées...',
        'completed_label': 'Accomplies',
        'total_debt': 'Total à rattraper',
        'remaining_debt': 'Restant',
        'remaining_short': 'Reste',
        'prayer_unit': 'Prières',
        'detailed_breakdown': 'Répartition détaillée',
        'estimated_end': 'Date de fin estimée',
        'no_debt_done': 'Aucune prière restante',
        'if_daily_goal': 'Si {n} prières par jour',
        'set_goal': 'Fixer objectif',
        'daily_short': 'Par jour',
        'tab_calculate': 'Calculer',
        'tab_track': 'Suivre',
        'tab_goal': 'Mon Objectif',
        'calc_card_title': 'Calcul des prières manquées',
        'birth_date': 'Date de naissance',
        'puberty_age': 'Âge de puberté (est.)',
        'prayer_start_date': 'Début de prière régulière',
        'monthly_exempt': 'Jours d\'exemption / mois',
        'age_unit': 'Ans',
        'day_unit': 'Jours',
        'invalid_dates': 'La date de début doit être après l\'âge de puberté.',
        'calculated_msg': '{days} jours calculés et enregistrés.',
        'log_full_day': 'Valider 1 journée (+{n})',
        'full_day_logged': '1 journée de prières enregistrée !',
        'edit_short': 'Modifier',
        'manual_edit_title': 'Modifier les prières restantes',
        'cancel': 'Annuler',
        'save': 'Enregistrer',
        'today_progress': 'Rattrapé aujourd\'hui',
        'quick_goals': 'Objectifs rapides',
        'goal_tip': 'Rattraper 1 prière après chaque prière aide à rester régulier (Objectif : {n}/jour).',
        'fiqh_disclaimer': 'Le calcul est estimé selon votre école juridique. Consultez un savant pour plus de précision.',
      },
      'es': {
        'page_title': 'Seguimiento de Qada',
        'page_subtitle': 'Recupera tus oraciones pendientes...',
        'completed_label': 'Completadas',
        'total_debt': 'Deuda Total',
        'remaining_debt': 'Restante',
        'remaining_short': 'Faltan',
        'prayer_unit': 'Oraciones',
        'detailed_breakdown': 'Desglose Detallado',
        'estimated_end': 'Fecha Estimada',
        'no_debt_done': 'Sin oraciones pendientes',
        'if_daily_goal': 'Si rezas {n} al día',
        'set_goal': 'Fijar Meta',
        'daily_short': 'Diario',
        'tab_calculate': 'Calcular',
        'tab_track': 'Seguir',
        'tab_goal': 'Mi Meta',
        'calc_card_title': 'Cálculo de Oraciones Qada',
        'birth_date': 'Fecha de nacimiento',
        'puberty_age': 'Edad de madurez (est.)',
        'prayer_start_date': 'Inicio de oración regular',
        'monthly_exempt': 'Días exentos al mes (opc.)',
        'age_unit': 'Años',
        'day_unit': 'Días',
        'invalid_dates': 'La fecha de inicio debe ser posterior a la madurez.',
        'calculated_msg': '{days} días calculados y guardados.',
        'log_full_day': 'Registrar 1 día (+{n})',
        'full_day_logged': '¡1 día completo registrado!',
        'edit_short': 'Editar',
        'manual_edit_title': 'Editar oraciones restantes',
        'cancel': 'Cancelar',
        'save': 'Guardar',
        'today_progress': 'Hoy completadas',
        'quick_goals': 'Metas diarias rápidas',
        'goal_tip': 'Rezar 1 oración pendiente tras cada oración diaria facilita la constancia (Meta: {n}/día).',
        'fiqh_disclaimer': 'El cálculo es estimado según su escuela jurídica. Consulte a un erudito para casos exactos.',
      },
      'id': {
        'page_title': 'Pelacak Qadha Shalat',
        'page_subtitle': 'Tunaikan shalat yang terlewat...',
        'completed_label': 'Selesai',
        'total_debt': 'Total Hutang',
        'remaining_debt': 'Sisa Hutang',
        'remaining_short': 'Sisa',
        'prayer_unit': 'Shalat',
        'detailed_breakdown': 'Rincian Shalat',
        'estimated_end': 'Perkiraan Selesai',
        'no_debt_done': 'Tidak ada hutang shalat',
        'if_daily_goal': 'Jika {n} shalat per hari',
        'set_goal': 'Atur Target',
        'daily_short': 'Harian',
        'tab_calculate': 'Hitung',
        'tab_track': 'Catat',
        'tab_goal': 'Targetku',
        'calc_card_title': 'Kalkulator Qadha Shalat',
        'birth_date': 'Tanggal Lahir',
        'puberty_age': 'Usia Baligh (Perkiraan)',
        'prayer_start_date': 'Mulai Shalat Rutin',
        'monthly_exempt': 'Hari Haid / Bulan (Opsional)',
        'age_unit': 'Thn',
        'day_unit': 'Hari',
        'invalid_dates': 'Tanggal mulai harus setelah usia baligh.',
        'calculated_msg': '{days} hari qadha shalat dihitung & disimpan.',
        'log_full_day': 'Catat 1 Hari Penuh (+{n})',
        'full_day_logged': '1 hari penuh tercatat. Semoga Allah menerima!',
        'edit_short': 'Ubah',
        'manual_edit_title': 'Ubah Sisa Qadha Shalat',
        'cancel': 'Batal',
        'save': 'Simpan',
        'today_progress': 'Tercatat Hari Ini',
        'quick_goals': 'Pilihan Target Harian',
        'goal_tip': 'Menunaikan 1 qadha setelah shalat fardhu menjaga konsistensi (Target: {n}/hari).',
        'fiqh_disclaimer': 'Perhitungan ini adalah perkiraan sesuai mazhab Anda. Konsultasikan dengan ulama untuk kepastian.',
      },
      'it': {
        'page_title': 'Monitoraggio Qada',
        'page_subtitle': 'Recupera le preghiere mancate...',
        'completed_label': 'Completate',
        'total_debt': 'Debito Totale',
        'remaining_debt': 'Rimanente',
        'remaining_short': 'Rimaste',
        'prayer_unit': 'Preghiere',
        'detailed_breakdown': 'Dettaglio Preghiere',
        'estimated_end': 'Fine Stimata',
        'no_debt_done': 'Nessuna preghiera rimanente',
        'if_daily_goal': 'Con {n} preghiere al giorno',
        'set_goal': 'Imposta Obiettivo',
        'daily_short': 'Giornaliero',
        'tab_calculate': 'Calcola',
        'tab_track': 'Registra',
        'tab_goal': 'Obiettivo',
        'calc_card_title': 'Calcolo Preghiere Qada',
        'birth_date': 'Data di nascita',
        'puberty_age': 'Età della maturità (stima)',
        'prayer_start_date': 'Inizio preghiera regolare',
        'monthly_exempt': 'Giorni esenti al mese',
        'age_unit': 'Anni',
        'day_unit': 'Giorni',
        'invalid_dates': 'La data di inizio deve essere successiva alla maturità.',
        'calculated_msg': '{days} giorni calcolati e salvati.',
        'log_full_day': 'Registra 1 giorno (+{n})',
        'full_day_logged': '1 giorno completo registrato!',
        'edit_short': 'Modifica',
        'manual_edit_title': 'Modifica preghiere rimanenti',
        'cancel': 'Annulla',
        'save': 'Salva',
        'today_progress': 'Oggi registrate',
        'quick_goals': 'Obiettivi rapidi',
        'goal_tip': 'Pregare 1 Qada dopo ogni preghiera aiuta a restare costanti (Obiettivo: {n}/giorno).',
        'fiqh_disclaimer': 'Il calcolo è stimato secondo la tua scuola giuridica. Consulta un sapiente per casi specifici.',
      },
      'ru': {
        'page_title': 'Трекер Каза-намазов',
        'page_subtitle': 'Восполняйте пропущенные намазы...',
        'completed_label': 'Восполнено',
        'total_debt': 'Общий долг',
        'remaining_debt': 'Осталось',
        'remaining_short': 'Ост.',
        'prayer_unit': 'Намаз',
        'detailed_breakdown': 'Подробно по намазам',
        'estimated_end': 'Примерное завершение',
        'no_debt_done': 'Пропущенных намазов нет',
        'if_daily_goal': 'При {n} намазах в день',
        'set_goal': 'Выбрать цель',
        'daily_short': 'В день',
        'tab_calculate': 'Расчет',
        'tab_track': 'Учет',
        'tab_goal': 'Цель',
        'calc_card_title': 'Расчет пропущенных намазов',
        'birth_date': 'Дата рождения',
        'puberty_age': 'Возраст совершеннолетия',
        'prayer_start_date': 'Начало регулярного намаза',
        'monthly_exempt': 'Дней освобождения в месяц',
        'age_unit': 'Лет',
        'day_unit': 'Дн.',
        'invalid_dates': 'Дата начала должна быть позже совершеннолетия.',
        'calculated_msg': 'Рассчитано и сохранено: {days} дн.',
        'log_full_day': 'Отметить 1 полный день (+{n})',
        'full_day_logged': '1 полный день восполнен! Да примет Аллах!',
        'edit_short': 'Изменить',
        'manual_edit_title': 'Изменить остаток намазов',
        'cancel': 'Отмена',
        'save': 'Сохранить',
        'today_progress': 'Восполнено сегодня',
        'quick_goals': 'Быстрый выбор цели',
        'goal_tip': 'Восполнение 1 намаза после каждого обязательного помогает не сбиваться (Цель: {n}/день).',
        'fiqh_disclaimer': 'Расчет является ориентировочным согласно вашему мазхабу. Для точного ответа обратитесь к алиму.',
      },
      'ur': {
        'page_title': 'قضا نماز ٹریکر',
        'page_subtitle': 'چھوٹی ہوئی نمازوں کی ادائیگی کریں...',
        'completed_label': 'مکمل شدہ',
        'total_debt': 'کل قضا نمازیں',
        'remaining_debt': 'باقی قضا',
        'remaining_short': 'باقی',
        'prayer_unit': 'نماز',
        'detailed_breakdown': 'تفصیلی تقسیم',
        'estimated_end': 'تکمیل کی متوقع تاریخ',
        'no_debt_done': 'کوئی قضا نماز باقی نہیں',
        'if_daily_goal': 'روزانہ {n} نمازیں پڑھنے پر',
        'set_goal': 'ہدف مقرر کریں',
        'daily_short': 'روزانہ',
        'tab_calculate': 'حساب لگائیں',
        'tab_track': 'ریکارڈ رکھیں',
        'tab_goal': 'میرا ہدف',
        'calc_card_title': 'قضا نمازوں کا حساب',
        'birth_date': 'تاریخ پیدائش',
        'puberty_age': 'بلوغت کی عمر (تقریباً)',
        'prayer_start_date': 'باقاعدہ نماز کی شروعات',
        'monthly_exempt': 'ماہانہ معافی کے دن (اختیاری)',
        'age_unit': 'سال',
        'day_unit': 'دن',
        'invalid_dates': 'شروع کی تاریخ بلوغت کے بعد ہونی چاہیے۔',
        'calculated_msg': '{days} دن کی قضا نمازیں محفوظ کر لی گئیں۔',
        'log_full_day': '1 مکمل دن درج کریں (+{n})',
        'full_day_logged': '1 مکمل دن کی قضا نماز درج ہو گئی!',
        'edit_short': 'ترمیم',
        'manual_edit_title': 'باقی قضا نمازوں میں ترمیم',
        'cancel': 'منسوخ',
        'save': 'محفوظ کریں',
        'today_progress': 'آج کی قضا نمازیں',
        'quick_goals': 'روزانہ ہدف منتخب کریں',
        'goal_tip': 'ہر فرض نماز کے بعد 1 قضا نماز پڑھنے سے تسلسل برقرار رہتا ہے (ہدف: {n}/دن)۔',
        'fiqh_disclaimer': 'یہ حساب فقہی اصولوں کے مطابق اندازاً ہے۔ حتمی رہنمائی کے لیے کسی عالمِ دین سے رجوع کریں۔',
      },
    };
    return strings[lang]?[key] ?? strings['en']?[key] ?? key;
  }
}

class _RingProgressPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _RingProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
