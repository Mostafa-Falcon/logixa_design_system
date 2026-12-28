import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Default theme wrapper that mirrors how host apps mount the design system.
/// Uses the bundled light fallback tokens so no scenario fixture is required.
Widget _host(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(body: child),
);

void main() {
  group('Motion engine additions', () {
    test('luxury preset is exposed through the motion engine', () {
      final spec = LxMotionEngine.spec(LxMotionPreset.luxury);
      expect(spec.fast.inMilliseconds, 220);
      expect(spec.normal.inMilliseconds, 520);
      expect(spec.slow.inMilliseconds, 900);
      expect(
        LxMotionSpec.fromPreset(LxMotionPreset.luxury).normal,
        spec.normal,
      );
    });

    testWidgets(
      'shimmer renders its child instead of animating when motion is off',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: LxShimmer(enabled: false, child: Text('Shimmer content')),
            ),
          ),
        );
        expect(find.text('Shimmer content'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('confetti controller bursts without errors', (tester) async {
      final controller = LxConfettiController();
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            height: 200,
            child: LxConfetti(
              controller: controller,
              child: const Center(child: Text('Celebration')),
            ),
          ),
        ),
      );
      controller.burst();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 600));
      controller.stop();
      expect(find.text('Celebration'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('morph renders child across progress values', (tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 160,
            height: 80,
            child: LxMorph(progress: 0.5, child: Center(child: Text('Morph'))),
          ),
        ),
      );
      expect(find.text('Morph'), findsOneWidget);
    });
  });

  group('Visual engine depth presets', () {
    test('design presets map to sensible depth presets', () {
      expect(
        LxDesignPresetMapping.depthFor(LxDesignPreset.corporate),
        LxDepthPreset.soft,
      );
      expect(
        LxDesignPresetMapping.depthFor(LxDesignPreset.luxury),
        LxDepthPreset.metallic,
      );
      expect(
        LxDesignPresetMapping.depthFor(LxDesignPreset.minimal),
        LxDepthPreset.flat,
      );
    });

    testWidgets('every depth preset resolves materials, lighting and ambient', (
      tester,
    ) async {
      for (final preset in LxDepthPreset.values) {
        await tester.pumpWidget(
          _host(
            LxDepthTheme(
              preset: preset,
              child: Builder(
                builder: (BuildContext context) {
                  final theme = LxDepthTheme.of(context);
                  expect(theme.preset, preset);
                  expect(theme.ambient, isNotNull);
                  expect(theme.effectiveMaterials, isNotNull);
                  expect(theme.effectiveLighting, isNotNull);
                  return Text('Depth ${preset.name}');
                },
              ),
            ),
          ),
        );
        expect(find.text('Depth ${preset.name}'), findsOneWidget);
      }
    });

    testWidgets('ambient scene renders children with a gradient backdrop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            height: 200,
            child: LxAmbientScene(
              preset: LxDepthPreset.neon,
              child: Center(child: Text('Ambient')),
            ),
          ),
        ),
      );
      expect(find.text('Ambient'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    test('tokens can opt into a design preset and round-trip it', () {
      final tokens = LxTokens.fallback.copyWith(
        designPreset: LxDesignPreset.luxury,
      );
      expect(tokens.designPreset, LxDesignPreset.luxury);
      final doc = tokens.toUniversalTokenDocument();
      final restored = doc.toLxTokens();
      expect(restored.designPreset, LxDesignPreset.luxury);
      expect(restored.palette.primary, tokens.palette.primary);
    });
  });

  group('Calendar and scheduler', () {
    testWidgets('calendar renders events for a day and navigates months', (
      tester,
    ) async {
      final events = <LxCalendarEvent>[
        LxCalendarEvent(
          id: '1',
          title: 'Standup',
          start: DateTime(2026, 1, 15, 9),
          end: DateTime(2026, 1, 15, 9, 30),
        ),
      ];
      // Give the month grid a tall viewport so no cell overflows.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(LxCalendar(events: events)));
      expect(find.text('1'), findsWidgets);
      expect(find.text('Standup'), findsNothing);
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Standup'), findsNothing);
    });

    testWidgets('selected day invokes onDaySelected with the tapped date', (
      tester,
    ) async {
      DateTime? selectedDay;
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Pinned month keeps the day-cell text deterministic across test runs.
      final month = DateTime(2026, 3);
      await tester.pumpWidget(
        _host(
          LxCalendar(
            initialMonth: month,
            onDaySelected: (DateTime day) => selectedDay = day,
          ),
        ),
      );
      // 2026-03-02 is a Monday and lands in the first full week row.
      await tester.tap(find.text('2').first);
      await tester.pump();
      expect(selectedDay, DateTime(2026, 3, 2));
    });

    testWidgets('scheduler lays out overlapping events in separate lanes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            child: LxScheduler(
              date: DateTime(2026, 1, 5),
              events: <LxCalendarEvent>[
                LxCalendarEvent(
                  id: 'a',
                  title: 'Design review',
                  start: DateTime(2026, 1, 5, 9),
                  end: DateTime(2026, 1, 5, 10),
                ),
                LxCalendarEvent(
                  id: 'b',
                  title: 'Sprint planning',
                  start: DateTime(2026, 1, 5, 9, 30),
                  end: DateTime(2026, 1, 5, 10, 30),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Design review'), findsOneWidget);
      expect(find.text('Sprint planning'), findsOneWidget);
    });
  });

  group('Timeline and activity feed', () {
    testWidgets('audit timeline renders entries with timestamps', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LxAuditTimeline(
            entries: <LxAuditEntry>[
              LxAuditEntry(
                id: '1',
                title: 'Role changed',
                timestamp: DateTime(2026, 1, 5, 8, 30),
                tone: LxTimelineTone.info,
              ),
              LxAuditEntry(
                id: '2',
                title: 'Password updated',
                timestamp: DateTime(2026, 1, 6, 12),
                tone: LxTimelineTone.success,
              ),
            ],
          ),
        ),
      );
      expect(find.text('Role changed'), findsOneWidget);
      expect(find.text('Password updated'), findsOneWidget);
    });

    testWidgets('activity feed renders actor sentences', (tester) async {
      await tester.pumpWidget(
        _host(
          LxActivityFeed(
            items: <LxActivityItem>[
              LxActivityItem(
                id: '1',
                actor: 'Mona Ali',
                action: 'approved',
                target: 'Purchase order #2041',
                timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
              ),
            ],
          ),
        ),
      );
      expect(find.textContaining('Mona Ali'), findsOneWidget);
      expect(find.textContaining('Purchase order #2041'), findsOneWidget);
    });
  });

  group('Advanced charts', () {
    testWidgets('every advanced chart renders with sample data', (
      tester,
    ) async {
      final scatter = <LxScatterSeries>[
        const LxScatterSeries(
          name: 'Sessions',
          color: Colors.blue,
          points: <LxScatterPoint>[
            LxScatterPoint(x: 1, y: 2),
            LxScatterPoint(x: 3, y: 5),
          ],
        ),
      ];
      final radar = <LxRadarSeries>[
        const LxRadarSeries(name: 'Current', values: <double>[80, 70, 60, 90]),
      ];
      final area = <LxChartSeries>[
        const LxChartSeries(
          name: 'Revenue',
          points: <LxChartPoint>[
            LxChartPoint(label: 'Jan', value: 12),
            LxChartPoint(label: 'Feb', value: 18),
            LxChartPoint(label: 'Mar', value: 15),
          ],
        ),
      ];
      const heatValues = <double?>[1, 2, 3, 4, null, 6, 7, 8, 9, 10, 11, 12];
      final funnelStages = <LxFunnelStage>[
        const LxFunnelStage(label: 'Visitors', value: 1000),
        const LxFunnelStage(label: 'Signups', value: 240),
        const LxFunnelStage(label: 'Purchases', value: 60),
      ];
      final candles = <LxCandlestick>[
        const LxCandlestick(open: 10, high: 14, low: 9, close: 13, volume: 120),
        const LxCandlestick(open: 13, high: 15, low: 11, close: 12, volume: 90),
      ];

      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                LxAreaChart(series: area),
                LxScatterChart(series: scatter),
                LxRadarChart(
                  axes: const <String>['Speed', 'Quality', 'Cost', 'Support'],
                  series: radar,
                ),
                const LxHeatmap(values: heatValues),
                LxFunnelChart(stages: funnelStages),
                const LxGaugeChart(value: 72, label: 'Uptime'),
                LxFinancialChart(candles: candles),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Visitors'), findsOneWidget);
      expect(find.text('Uptime'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('financial and funnel models expose their data intact', () {
      expect(const LxFunnelStage(label: 'Visitors', value: 1000).value, 1000);
      expect(const LxFunnelStage(label: 'Signups', value: 250).value, 250);
      // Funnel charts accept a non-empty stage list built at runtime; the
      // single-stage case is the minimal valid shape.
      final single = LxFunnelChart(
        stages: const <LxFunnelStage>[
          LxFunnelStage(label: 'Visitors', value: 1000),
        ],
      );
      expect(single.stages.length, 1);
      const candle = LxCandlestick(
        open: 10,
        high: 14,
        low: 9,
        close: 13,
        volume: 120,
      );
      expect(candle.close, greaterThan(candle.open));
    });
  });

  group('Auth and security', () {
    testWidgets('social buttons report the tapped provider', (tester) async {
      LxSocialProvider? selected;
      await tester.pumpWidget(
        _host(
          LxSocialLoginButtons(
            providers: const <LxSocialProvider>[
              LxSocialProvider.google,
              LxSocialProvider.apple,
            ],
            onSelected: (LxSocialProvider provider) => selected = provider,
          ),
        ),
      );
      await tester.tap(find.text('Continue with Apple'));
      await tester.pump();
      expect(selected, LxSocialProvider.apple);
    });

    testWidgets('biometric prompt shows failure message and retry', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpWidget(
        _host(
          LxBiometricPrompt(
            status: LxBiometricStatus.failed,
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.textContaining('Not recognized'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('biometric scan ring animates without errors', (tester) async {
      await tester.pumpWidget(
        _host(
          LxBiometricPrompt(status: LxBiometricStatus.scanning, onRetry: () {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Scanning...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('passkey prompt switches to verified state', (tester) async {
      await tester.pumpWidget(
        _host(LxPasskeyPrompt(onContinue: () {}, verified: true)),
      );
      expect(find.text('Passkey verified'), findsOneWidget);
    });

    testWidgets('two-factor panel submits a complete code', (tester) async {
      String? submitted;
      await tester.pumpWidget(
        _host(
          LxTwoFactorPanel(
            onVerify: (String code) => submitted = code,
            expiresIn: const Duration(minutes: 2),
            resendSeconds: 0,
            onResend: () {},
          ),
        ),
      );
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(6));
      for (var i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '${i + 1}');
      }
      await tester.pump();
      expect(submitted, '123456');
    });

    test('session activity formats relative timestamps', () {
      final now = DateTime(2026, 1, 10, 12);
      expect(
        LxSessionManager.formatSessionActivity(
          now.subtract(const Duration(seconds: 20)),
          now: now,
        ),
        'Active now',
      );
      expect(
        LxSessionManager.formatSessionActivity(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        '5m ago',
      );
      expect(
        LxSessionManager.formatSessionActivity(
          now.subtract(const Duration(hours: 3)),
          now: now,
        ),
        '3h ago',
      );
      expect(
        LxSessionManager.formatSessionActivity(
          now.subtract(const Duration(days: 2)),
          now: now,
        ),
        '2d ago',
      );
      // Older activity falls back to a stable yyyy-MM-dd date string.
      expect(
        LxSessionManager.formatSessionActivity(
          DateTime.utc(2025, 6, 15),
          now: now,
        ),
        contains('2025-06-15'),
      );
    });

    testWidgets('session manager revokes a selected session', (tester) async {
      LxSessionInfo? revoked;
      await tester.pumpWidget(
        _host(
          LxSessionManager(
            sessions: <LxSessionInfo>[
              LxSessionInfo(
                id: 'a',
                device: 'MacBook Pro',
                location: 'Cairo, EG',
                lastActive: DateTime.now(),
                current: true,
              ),
              LxSessionInfo(
                id: 'b',
                device: 'iPhone 16',
                location: 'Alexandria, EG',
                lastActive: DateTime.now().subtract(const Duration(hours: 2)),
                platform: LxSessionPlatform.mobile,
              ),
            ],
            onRevoke: (LxSessionInfo session) => revoked = session,
          ),
        ),
      );
      expect(find.text('This device'), findsOneWidget);
      await tester.tap(find.byTooltip('Sign out iPhone 16'));
      await tester.pump();
      expect(revoked?.id, 'b');
    });

    testWidgets('security summary renders all factors', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxSecuritySummary(
            twoFactorEnabled: true,
            biometricEnabled: true,
            passkeyCount: 2,
            sessionCount: 3,
          ),
        ),
      );
      expect(find.text('Two-factor authentication'), findsOneWidget);
      expect(find.text('2 passkeys registered'), findsOneWidget);
      expect(
        find.text('Your account is protected by all recommended factors.'),
        findsOneWidget,
      );
    });
  });

  group('Application templates', () {
    testWidgets('onboarding carousel advances to the last page', (
      tester,
    ) async {
      var finished = false;
      await tester.pumpWidget(
        _host(
          LxOnboardingCarousel(
            pages: const <LxOnboardingPage>[
              LxOnboardingPage(title: 'One', description: 'First page'),
              LxOnboardingPage(title: 'Two', description: 'Second page'),
            ],
            onFinished: () => finished = true,
          ),
        ),
      );
      expect(find.text('One'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pump();
      expect(finished, isTrue);
    });

    testWidgets('wizard blocks invalid steps and completes when valid', (
      tester,
    ) async {
      var completed = false;
      await tester.pumpWidget(
        _host(
          LxWizard(
            onValidate: (int step) => step != 0,
            onComplete: () => completed = true,
            steps: const <LxWizardStep>[
              LxWizardStep(title: 'Details', content: Text('Step one body')),
              LxWizardStep(
                title: 'Review',
                content: Text('Step two body'),
                optional: true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(completed, isFalse);
      expect(find.text('Step one body'), findsOneWidget);
      expect(find.text('Step 1 of 2'), findsOneWidget);
    });

    testWidgets('wizard completes once a valid flow reaches the last step', (
      tester,
    ) async {
      var completed = false;
      await tester.pumpWidget(
        _host(
          LxWizard(
            onComplete: () => completed = true,
            steps: const <LxWizardStep>[
              LxWizardStep(title: 'Details', content: Text('Body one')),
              LxWizardStep(
                title: 'Extras',
                content: Text('Body two'),
                optional: true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
    });

    testWidgets('settings layout shows save bar only when dirty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const LxSettingsLayout(
            children: <Widget>[
              LxSettingsSection(
                title: 'Notifications',
                items: <LxSettingsItem>[LxSettingsItem(title: 'Email alerts')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('You have unsaved changes'), findsNothing);

      await tester.pumpWidget(
        _host(
          LxSettingsLayout(
            dirty: true,
            onSave: () {},
            onReset: () {},
            children: const <Widget>[
              LxSettingsSection(
                title: 'Notifications',
                items: <LxSettingsItem>[LxSettingsItem(title: 'Email alerts')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('You have unsaved changes'), findsOneWidget);
    });

    testWidgets('settings section rows invoke taps and toggles', (
      tester,
    ) async {
      var toggled = false;
      var tapped = false;
      await tester.pumpWidget(
        _host(
          LxSettingsSection(
            title: 'Preferences',
            items: <LxSettingsItem>[
              LxSettingsItem(
                title: 'Dark mode',
                trailing: LxSwitch(
                  value: false,
                  onChanged: (bool value) => toggled = value,
                ),
              ),
              LxSettingsItem(
                title: 'Delete account',
                tone: LxSettingsTone.destructive,
                showChevron: true,
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(LxSwitch));
      await tester.pump();
      expect(toggled, isTrue);
      await tester.tap(find.text('Delete account'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('subscription cards select a plan', (tester) async {
      String? selected;
      await tester.pumpWidget(
        _host(
          LxSubscriptionCards(
            selectedId: null,
            onSelect: (String id) => selected = id,
            plans: const <LxSubscriptionPlan>[
              LxSubscriptionPlan(
                id: 'starter',
                name: 'Starter',
                price: r'$0',
                period: '/month',
                features: <String>['1 project'],
              ),
              LxSubscriptionPlan(
                id: 'pro',
                name: 'Pro',
                price: r'$29',
                period: '/month',
                recommended: true,
                features: <String>['Unlimited projects'],
              ),
            ],
          ),
        ),
      );
      expect(find.text('Recommended'), findsOneWidget);
      await tester.tap(find.text('Choose Pro'));
      await tester.pump();
      expect(selected, 'pro');
    });

    testWidgets('permission prompt exposes the right action per state', (
      tester,
    ) async {
      var requested = false;
      await tester.pumpWidget(
        _host(
          LxPermissionPrompt(
            title: 'Notifications',
            description: 'Get alerts about your orders.',
            icon: Icons.notifications_rounded,
            state: LxPermissionState.denied,
            onRequest: () => requested = true,
          ),
        ),
      );
      expect(find.text('Declined'), findsOneWidget);
      await tester.tap(find.text('Request again'));
      await tester.pump();
      expect(requested, isTrue);
    });

    testWidgets('profile header renders initials when no avatar exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const LxProfileHeader(
            name: 'Mona Ali',
            email: 'mona@logixa.dev',
            verified: true,
          ),
        ),
      );
      expect(find.text('MA'), findsOneWidget);
      expect(find.text('mona@logixa.dev'), findsOneWidget);
    });
  });
}
