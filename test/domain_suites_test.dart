import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets(
    'Chat suite renders bubbles, voice, files, typing, composer & quick replies',
    (WidgetTester tester) async {
      var voiceToggled = false;
      var sent = '';
      var quick = '';

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const LxConversationTile(
                    name: 'عميل 1',
                    lastMessage: 'مرحباً',
                    time: '12:00',
                    unreadCount: 3,
                    isOnline: true,
                    isPinned: true,
                  ),
                  const LxChatDateDivider(label: 'اليوم'),
                  LxChatBubble(
                    message: 'رسالة مع صوت وملف',
                    isMe: true,
                    timestamp: '12:01',
                    replyTo: const LxChatReplyPreview(
                      senderName: 'عميل 1',
                      snippet: 'مرحباً',
                    ),
                    reactions: const <LxChatReaction>[
                      LxChatReaction(emoji: '👍', count: 2, reacted: true),
                    ],
                    attachment: Column(
                      children: <Widget>[
                        LxVoiceMessageBubble(
                          durationLabel: '0:20',
                          isPlaying: false,
                          isMe: true,
                          onTogglePlay: () => voiceToggled = true,
                        ),
                        const SizedBox(height: 6),
                        const LxChatFileAttachment(
                          fileName: 'receipt.pdf',
                          fileSize: '200 KB',
                          isMe: true,
                        ),
                      ],
                    ),
                  ),
                  const LxTypingIndicator(label: 'يكتب'),
                  LxQuickReplies(
                    replies: const <String>['تم'],
                    onSelected: (String r) => quick = r,
                  ),
                  LxChatComposer(onSend: (String m) => sent = m),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.tap(find.text('تم'));
      await tester.enterText(find.byType(TextField), 'أهلاً بكم');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(voiceToggled, isTrue);
      expect(quick, 'تم');
      expect(sent, 'أهلاً بكم');
    },
  );

  testWidgets('Delivery, Maps, FileUpload, Store, Marketing and Charts work', (
    WidgetTester tester,
  ) async {
    var qty = 1;
    var cat = 'all';
    var countdownDone = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    LxMapOverlayScaffold(
                      height: 160,
                      map: const SizedBox.expand(),
                      topStart: const LxMapStatusBanner(
                        message: 'تحديد المنطقة',
                      ),
                      topEnd: const LxMapLegendPill(
                        items: <LxMapLegendItem>[
                          LxMapLegendItem(label: 'السائق', color: Colors.green),
                        ],
                      ),
                      bottomEnd: LxMapControlsDock(onZoomIn: () {}),
                    ),
                    const LxDriverCard(
                      name: 'كريم',
                      vehicleLabel: 'دراجة',
                      rating: '4.9',
                      etaLabel: '10 د',
                    ),
                    const LxDeliveryTimeline(
                      steps: <LxDeliveryStep>[
                        LxDeliveryStep(title: 'تم الاستلام', completed: true),
                        LxDeliveryStep(title: 'في الطريق', active: true),
                      ],
                    ),
                    LxFileUploadZone(onTap: () {}),
                    const LxAttachmentCard(
                      fileName: 'id.png',
                      fileSize: '500 KB',
                      progress: 0.6,
                    ),
                    LxCategoryChipBar<String>(
                      selected: cat,
                      onSelected: (String c) => setState(() => cat = c),
                      items: const <LxCategoryItem<String>>[
                        LxCategoryItem<String>(value: 'all', label: 'الكل'),
                        LxCategoryItem<String>(value: 'new', label: 'جديد'),
                      ],
                    ),
                    LxProductCard(
                      title: 'منتج مميز',
                      price: '250 ج.م',
                      oldPrice: '300 ج.م',
                      discountBadge: '-17%',
                      rating: 4.5,
                      quantity: qty,
                      onQuantityChanged: (int v) => setState(() => qty = v),
                    ),
                    const LxPromoBanner(title: 'عرض', subtitle: 'خصم خاص'),
                    const LxCouponCard(
                      code: 'SAVE10',
                      discountText: '10%',
                      title: 'كوبون',
                    ),
                    LxCountdownBadge(
                      duration: const Duration(seconds: 2),
                      onFinished: () => countdownDone = true,
                    ),
                    const LxCartSummaryCard(subtotal: '250', total: '250'),
                    const LxCheckoutStepper(
                      steps: <String>['السلة', 'الدفع'],
                      currentStep: 1,
                    ),
                    const LxLineChart(
                      points: <LxChartPoint>[
                        LxChartPoint(label: '1', value: 10),
                        LxChartPoint(label: '2', value: 30),
                      ],
                    ),
                    const LxBarChart(
                      points: <LxChartPoint>[
                        LxChartPoint(label: 'أ', value: 20),
                        LxChartPoint(label: 'ب', value: 40),
                      ],
                    ),
                    const LxDonutChart(
                      segments: <LxDonutSegment>[
                        LxDonutSegment(
                          label: 'أ',
                          value: 60,
                          color: Colors.blue,
                        ),
                        LxDonutSegment(
                          label: 'ب',
                          value: 40,
                          color: Colors.teal,
                        ),
                      ],
                    ),
                    const LxSparkline(values: <double>[1, 4, 2, 5]),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.ensureVisible(find.text('جديد'));
    await tester.tap(find.text('جديد'));
    await tester.ensureVisible(find.byIcon(Icons.add_rounded).last);
    await tester.tap(find.byIcon(Icons.add_rounded).last);
    await tester.pump(const Duration(seconds: 3));

    expect(cat, 'new');
    expect(qty, 2);
    expect(countdownDone, isTrue);
    expect(find.text('SAVE10'), findsOneWidget);
  });
}
