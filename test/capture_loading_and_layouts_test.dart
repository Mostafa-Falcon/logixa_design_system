import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  setUpAll(() {
    LxFonts.configure(allowRuntimeFetching: false);
  });

  testWidgets(
    'LxCaptureArea captures PNG bytes and opens WhatsApp share sheet',
    (WidgetTester tester) async {
      final controller = LxCaptureController();
      Uint8List? sharedBytes;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Column(
                  children: <Widget>[
                    LxCaptureArea(
                      controller: controller,
                      padding: const EdgeInsets.all(16),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          LxText.heading('فاتورة #901'),
                          LxInfoRow(label: 'الإجمالي', value: '500 ج.م'),
                        ],
                      ),
                    ),
                    LxButton(
                      label: 'مشاركة واتساب',
                      onPressed: () => showLxScreenshotShareSheet(
                        context: context,
                        controller: controller,
                        pixelRatio: 1,
                        onShareWhatsApp: (Uint8List bytes) =>
                            sharedBytes = bytes,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('مشاركة واتساب'));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 120));
      });
      await tester.pumpAndSettle();

      expect(find.text('مشاركة لقطة الشاشة'), findsOneWidget);
      expect(find.text('إرسال عبر واتساب'), findsOneWidget);

      await tester.tap(find.text('إرسال عبر واتساب'));
      await tester.pumpAndSettle();

      expect(sharedBytes, isNotNull);
      expect(sharedBytes!.isNotEmpty, isTrue);
    },
  );

  testWidgets(
    'All loading states, error state, offline banner & async builder work',
    (WidgetTester tester) async {
      var retried = false;
      var loading = true;
      String? error;
      List<String>? data;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const LxOfflineBanner(isOffline: true),
                      const LxLoader(),
                      const LxLoader(variant: LxLoaderVariant.pulseDots),
                      const LxLoader(variant: LxLoaderVariant.ring3D),
                      const LxLoader(variant: LxLoaderVariant.linear),
                      const LxSkeletonList(itemCount: 2),
                      const LxSkeletonTable(rows: 2, columns: 3),
                      const LxSkeletonGrid(itemCount: 2, linesPerCard: 1),
                      LxAsyncStateBuilder<List<String>>(
                        loading: loading,
                        error: error,
                        data: data,
                        isEmpty: data?.isEmpty ?? false,
                        onRetry: () => retried = true,
                        builder: (_, List<String> items) => Text(items.first),
                      ),
                      LxButton(
                        label: 'حالة خطأ',
                        onPressed: () => setState(() {
                          loading = false;
                          error = 'فشل الاتصال بالخادم';
                        }),
                      ),
                      LxButton(
                        label: 'حالة فارغة',
                        onPressed: () => setState(() {
                          loading = false;
                          error = null;
                          data = <String>[];
                        }),
                      ),
                      LxButton(
                        label: 'حالة بيانات',
                        onPressed: () => setState(() {
                          loading = false;
                          error = null;
                          data = <String>['تم التحميل بنجاح'];
                        }),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(find.byType(LxPageLoader), findsOneWidget);
      expect(find.textContaining('لا يوجد اتصال بالإنترنت'), findsOneWidget);

      await tester.ensureVisible(find.text('حالة خطأ'));
      await tester.tap(find.text('حالة خطأ'));
      await tester.pump();
      expect(find.text('فشل الاتصال بالخادم'), findsOneWidget);
      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, isTrue);

      await tester.ensureVisible(find.text('حالة فارغة'));
      await tester.tap(find.text('حالة فارغة'));
      await tester.pump();
      expect(find.text('لا توجد بيانات'), findsOneWidget);

      await tester.ensureVisible(find.text('حالة بيانات'));
      await tester.tap(find.text('حالة بيانات'));
      await tester.pump();
      expect(find.text('تم التحميل بنجاح'), findsOneWidget);
    },
  );

  testWidgets(
    'LxAuthLayout, LxFormSection, LxListTile, StickyFooter, AvatarGroup, Signature, Prompt & TopToast work',
    (WidgetTester tester) async {
      final sigController = LxSignatureController();
      addTearDown(sigController.dispose);
      String? promptResult;
      var dialTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: LxAuthLayout(
            brandTitle: 'Logixa ERP',
            brandSubtitle: 'منظومة الأعمال',
            highlights: const <LxAuthHighlight>[
              LxAuthHighlight(title: 'أمان عالي'),
            ],
            form: Builder(
              builder: (BuildContext context) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const LxFormSection(
                      title: 'بيانات الدخول',
                      children: <Widget>[
                        LxInput(label: 'المستخدم'),
                        LxInput(label: 'كلمة المرور', obscureText: true),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const LxDividerLabel(label: 'أو'),
                    const SizedBox(height: 10),
                    const LxAvatarGroup(
                      names: <String>['أحمد', 'سارة', 'كريم', 'مصطفى', 'عمر'],
                    ),
                    const SizedBox(height: 10),
                    LxListTile(
                      title: 'إعدادات الطابعة',
                      subtitle: 'جاهز',
                      leadingIcon: Icons.print_rounded,
                      onTap: () {},
                    ),
                    const SizedBox(height: 10),
                    LxSignaturePad(controller: sigController, height: 100),
                    const SizedBox(height: 10),
                    LxStickyFooterBar(
                      summaryTitle: 'الإجمالي',
                      summaryValue: '250 ج.م',
                      actions: <Widget>[
                        LxButton(
                          label: 'إدخال ملاحظة',
                          size: LxButtonSize.small,
                          onPressed: () async {
                            promptResult = await showLxPromptDialog(
                              context: context,
                              title: 'ملاحظة',
                              inputLabel: 'النص',
                              initialValue: 'توصيل سريع',
                            );
                          },
                        ),
                        LxButton(
                          label: 'تنبيه علوي',
                          size: LxButtonSize.small,
                          onPressed: () => showLxToast(
                            context: context,
                            position: LxToastPosition.topEnd,
                            message: 'إشعار أعلى الشاشة',
                          ),
                        ),
                      ],
                    ),
                    LxSpeedDial(
                      actions: <LxSpeedDialAction>[
                        LxSpeedDialAction(
                          label: 'إجراء 1',
                          icon: Icons.bolt_rounded,
                          onTap: () => dialTapped = true,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('+1'), findsOneWidget);
      expect(find.text('إعدادات الطابعة'), findsOneWidget);

      await tester.ensureVisible(find.text('تنبيه علوي'));
      await tester.tap(find.text('تنبيه علوي'));
      await tester.pump();
      expect(find.text('إشعار أعلى الشاشة'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));

      await tester.ensureVisible(find.byIcon(Icons.add_rounded));
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(find.text('إجراء 1'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.bolt_rounded));
      expect(dialTapped, isTrue);

      await tester.ensureVisible(find.text('إدخال ملاحظة'));
      await tester.tap(find.text('إدخال ملاحظة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('تأكيد'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(promptResult, 'توصيل سريع');
    },
  );

  testWidgets(
    'Stacked LxToast (loading -> success), ContextMenu, PickerSheet, PinPad & ReceiptCard work',
    (WidgetTester tester) async {
      String? contextChoice;
      String? pickedBranch;
      String? completedPin;
      late LxToastHandle handle;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LxContextMenuRegion<String>(
                        items: const <LxActionMenuItem<String>>[
                          LxActionMenuItem<String>(
                            value: 'copy',
                            label: 'نسخ الصف',
                          ),
                        ],
                        onSelected: (String v) => contextChoice = v,
                        child: const SizedBox(
                          height: 44,
                          child: Center(child: Text('انقر بالزر الأيمن')),
                        ),
                      ),
                      const SizedBox(height: 180),
                      LxButton(
                        label: 'اختبار Toast',
                        onPressed: () {
                          LxToast.info(context, 'تنبيه أول');
                          handle = LxToast.loading(context, 'جاري الحفظ...');
                        },
                      ),
                      LxButton(
                        label: 'تحديث Toast',
                        onPressed: () => handle.update(
                          title: 'تم بنجاح',
                          message: 'اكتمل الحفظ',
                          tone: LxToastTone.success,
                          duration: const Duration(seconds: 2),
                        ),
                      ),
                      LxButton(
                        label: 'فتح المختار',
                        onPressed: () async {
                          pickedBranch = await showLxPickerSheet<String>(
                            context: context,
                            title: 'اختر الفرع',
                            items: const <String>['الرئيسي', 'المعادي'],
                            itemTitle: (String s) => s,
                          );
                        },
                      ),
                      LxPinPad(onCompleted: (String p) => completedPin = p),
                      const LxReceiptCard(
                        businessName: 'Logixa',
                        receiptNumber: 'R-10',
                        dateLabel: '2026-12-24',
                        lines: <LxReceiptLine>[
                          LxReceiptLine(
                            name: 'خدمة',
                            quantity: '1',
                            total: '100',
                          ),
                        ],
                        totalLabel: '100 ج.م',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      // Stacked Toast + loading->success transition + dismissAll cleanup
      await tester.tap(find.text('اختبار Toast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(find.text('تنبيه أول'), findsOneWidget);
      expect(find.text('جاري الحفظ...'), findsOneWidget);

      await tester.ensureVisible(find.text('تحديث Toast'));
      await tester.tap(find.text('تحديث Toast'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(find.text('تم بنجاح'), findsOneWidget);
      expect(find.text('اكتمل الحفظ'), findsOneWidget);
      LxToast.dismissAll();
      await tester.pump();

      // Right-click context menu
      final target = find.text('انقر بالزر الأيمن');
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.addPointer(location: tester.getCenter(target));
      await gesture.down(tester.getCenter(target));
      await gesture.up();
      await tester.pump();
      expect(find.text('نسخ الصف'), findsOneWidget);
      await tester.tap(find.text('نسخ الصف'));
      await tester.pump();
      expect(contextChoice, 'copy');

      // PinPad entry
      final pin1 = find.descendant(
        of: find.byType(LxPinPad),
        matching: find.text('1'),
      );
      await tester.ensureVisible(find.byType(LxPinPad));
      await tester.tap(pin1);
      await tester.tap(
        find.descendant(of: find.byType(LxPinPad), matching: find.text('2')),
      );
      await tester.tap(
        find.descendant(of: find.byType(LxPinPad), matching: find.text('3')),
      );
      await tester.tap(
        find.descendant(of: find.byType(LxPinPad), matching: find.text('4')),
      );
      await tester.pump();
      expect(completedPin, '1234');

      // Searchable picker sheet
      await tester.ensureVisible(find.text('فتح المختار'));
      await tester.tap(find.text('فتح المختار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المعادي'));
      await tester.pumpAndSettle();
      expect(pickedBranch, 'المعادي');
    },
  );
}
