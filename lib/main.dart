import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/fasting_provider.dart';
import 'screens/fasting_stage_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/record_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/healthy_eating_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_palette.dart';
import 'widgets/app_bottom_navigation.dart';
import 'widgets/fasting_end_time_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko_KR');
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => FastingProvider(
        storageService: StorageService(),
        notificationService: notificationService,
      )..initialize(),
      child: const FastingLogApp(),
    ),
  );
}

class FastingLogApp extends StatelessWidget {
  const FastingLogApp({super.key});

  static const _previewScreen = String.fromEnvironment('PREVIEW_SCREEN');

  @override
  Widget build(BuildContext context) {
    return Consumer<FastingProvider>(
      builder: (context, fastingProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: '단식노트',
          locale: const Locale('ko', 'KR'),
          supportedLocales: const [Locale('ko', 'KR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          themeMode: fastingProvider.themeMode,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          home: _previewScreen == 'fasting_stage_detail'
              ? const FastingStageDetailScreen()
              : const AppShell(),
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme =
        (brightness == Brightness.light
                ? const ColorScheme.light(
                    primary: AppPalette.accent,
                    onPrimary: AppPalette.white,
                    secondary: AppPalette.accentSoft,
                    onSecondary: AppPalette.white,
                    surface: AppPalette.white,
                    onSurface: AppPalette.textPrimary,
                    error: AppPalette.accentSoft,
                    onError: AppPalette.white,
                    outline: AppPalette.shadow,
                    shadow: AppPalette.shadow,
                    surfaceTint: Colors.transparent,
                  )
                : const ColorScheme.dark(
                    primary: AppPalette.accent,
                    onPrimary: AppPalette.white,
                    secondary: AppPalette.accentSoft,
                    onSecondary: AppPalette.white,
                    surface: AppPalette.darkCardBackground,
                    onSurface: AppPalette.darkTextPrimary,
                    error: AppPalette.accentSoft,
                    onError: AppPalette.white,
                    outline: AppPalette.darkBorder,
                    shadow: AppPalette.darkShadow,
                    surfaceTint: Colors.transparent,
                  ))
            .copyWith(
              primaryContainer: AppPalette.accentSoft,
              onPrimaryContainer: AppPalette.white,
              secondaryContainer: brightness == Brightness.light
                  ? AppPalette.surface
                  : AppPalette.darkSurface,
              onSecondaryContainer: brightness == Brightness.light
                  ? AppPalette.textPrimary
                  : AppPalette.darkTextPrimary,
              tertiary: brightness == Brightness.light
                  ? AppPalette.textMuted
                  : AppPalette.darkTextMuted,
              onTertiary: AppPalette.white,
              tertiaryContainer: brightness == Brightness.light
                  ? AppPalette.surface
                  : AppPalette.darkCardHighlight,
              onTertiaryContainer: brightness == Brightness.light
                  ? AppPalette.textPrimary
                  : AppPalette.darkTextPrimary,
              surfaceContainerLowest: brightness == Brightness.light
                  ? AppPalette.white
                  : AppPalette.darkButton,
              surfaceContainerLow: brightness == Brightness.light
                  ? AppPalette.white
                  : AppPalette.darkCardBackground,
              surfaceContainer: brightness == Brightness.light
                  ? AppPalette.surface
                  : AppPalette.darkSurface,
              surfaceContainerHigh: brightness == Brightness.light
                  ? AppPalette.white
                  : AppPalette.darkCardBackground,
              surfaceContainerHighest: brightness == Brightness.light
                  ? AppPalette.surface
                  : AppPalette.darkCardHighlight,
              onSurfaceVariant: brightness == Brightness.light
                  ? AppPalette.textSecondary
                  : AppPalette.darkTextSecondary,
              outlineVariant: brightness == Brightness.light
                  ? AppPalette.shadow.withValues(alpha: 0.35)
                  : AppPalette.darkBorder,
              inverseSurface: brightness == Brightness.light
                  ? AppPalette.textPrimary
                  : AppPalette.white,
              onInverseSurface: brightness == Brightness.light
                  ? AppPalette.white
                  : AppPalette.textPrimary,
            );

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Pretendard',
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? AppPalette.white
          : AppPalette.darkBackground,
    );

    final textTheme = base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: brightness == Brightness.light
            ? AppPalette.white
            : AppPalette.darkCardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dividerTheme: DividerThemeData(
        color: brightness == Brightness.light
            ? AppPalette.shadow.withValues(alpha: 0.35)
            : AppPalette.darkBorder,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? AppPalette.textPrimary
            : AppPalette.darkCardHighlight,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: brightness == Brightness.light
              ? AppPalette.white
              : AppPalette.darkTextPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? AppPalette.surface
            : AppPalette.darkCardHighlight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: brightness == Brightness.light
                ? AppPalette.shadow.withValues(alpha: 0.35)
                : AppPalette.darkBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppPalette.accent, width: 1.4),
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(
          color: brightness == Brightness.light
              ? AppPalette.textSecondary
              : AppPalette.darkTextSecondary,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: brightness == Brightness.light
              ? AppPalette.textMuted
              : AppPalette.darkTextMuted,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: brightness == Brightness.light
            ? AppPalette.white
            : AppPalette.darkCardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppPalette.accent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.textPrimary,
          foregroundColor: AppPalette.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppPalette.accent),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brightness == Brightness.light
              ? AppPalette.textPrimary
              : AppPalette.darkTextPrimary,
          side: BorderSide(
            color: brightness == Brightness.light
                ? AppPalette.shadow.withValues(alpha: 0.35)
                : AppPalette.darkBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppPalette.accent;
            }
            return brightness == Brightness.light
                ? AppPalette.surface
                : AppPalette.darkCardHighlight;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppPalette.white;
            }
            return brightness == Brightness.light
                ? AppPalette.textPrimary
                : AppPalette.darkTextPrimary;
          }),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.selected)
                  ? AppPalette.accent
                  : brightness == Brightness.light
                  ? AppPalette.shadow.withValues(alpha: 0.35)
                  : AppPalette.darkBorder,
            ),
          ),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppPalette.white;
            }
            return brightness == Brightness.light
                ? AppPalette.textSecondary
                : AppPalette.darkTextSecondary;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  static const _defaultInitialTab = int.fromEnvironment(
    'INITIAL_TAB',
    defaultValue: 0,
  );
  static const _longFastPromptThreshold = Duration(hours: 24);

  int _selectedIndex = _defaultInitialTab.clamp(0, 4);
  bool _isLongFastPromptOpen = false;
  DateTime? _acknowledgedLongFastStartTime;

  static const _screens = [
    HomeScreen(),
    StatsScreen(),
    HealthyEatingScreen(),
    RecordScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FastingProvider>();
    _scheduleLongFastPromptIfNeeded(provider);

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  void _scheduleLongFastPromptIfNeeded(FastingProvider provider) {
    final startTime = provider.lastMealTime;

    if (startTime == null) {
      _acknowledgedLongFastStartTime = null;
      return;
    }

    if (provider.fastingDuration < _longFastPromptThreshold) {
      _acknowledgedLongFastStartTime = null;
      return;
    }

    if (!provider.isInitialized ||
        _isLongFastPromptOpen ||
        _acknowledgedLongFastStartTime == startTime) {
      return;
    }

    _isLongFastPromptOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }

      final decision = await showDialog<_LongFastDecision>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('아직 공복 상태이신가요?'),
            content: Text(
              '단식이 24시간을 넘겼어요. 계속 기록할지, 마지막 식사 시간을 입력하고 종료할지 선택해주세요.',
              style: Theme.of(dialogContext).textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(_LongFastDecision.stop);
                },
                child: const Text('중단하기'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(
                    dialogContext,
                  ).pop(_LongFastDecision.continueFasting);
                },
                child: const Text('계속하기'),
              ),
            ],
          );
        },
      );

      if (!mounted) {
        return;
      }

      if (decision == _LongFastDecision.stop) {
        final endedAt = await showDialog<DateTime>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return FastingEndTimeDialog(
              startedAt: startTime,
              initialEndedAt: DateTime.now(),
            );
          },
        );

        if (!mounted) {
          return;
        }

        if (endedAt != null) {
          await context.read<FastingProvider>().finishFastAt(endedAt);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('입력한 시간으로 단식을 종료했어요.')),
            );
          }
          _acknowledgedLongFastStartTime = null;
        } else {
          _acknowledgedLongFastStartTime = startTime;
        }
      } else {
        _acknowledgedLongFastStartTime = startTime;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('단식을 계속 기록할게요.')));
      }

      _isLongFastPromptOpen = false;
    });
  }
}

enum _LongFastDecision { continueFasting, stop }
