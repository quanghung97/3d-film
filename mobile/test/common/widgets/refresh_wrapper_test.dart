import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';

void main() {
  for (final loading in [false, true]) {
    testWidgets(
      loading
          ? 'does not paginate while loading'
          : 'does not paginate when disabled',
      (tester) async {
        var calls = 0;
        await _pumpPagination(
          tester,
          () => calls++,
          canLoadMore: loading,
          isLoadingMore: loading,
        );
        final context = tester.element(
          find.byKey(AskConversationListKey.scrollable),
        );
        ScrollStartNotification(
          metrics: _metrics(20),
          context: context,
          dragDetails: DragStartDetails(),
        ).dispatch(context);
        ScrollUpdateNotification(
          metrics: _metrics(40),
          context: context,
          scrollDelta: 20,
        ).dispatch(context);
        expect(calls, 0);
      },
    );
  }
  testWidgets('top bounce never requests another page', (tester) async {
    var calls = 0;
    await _pumpPagination(tester, () => calls++);
    final context = tester.element(
      find.byKey(AskConversationListKey.scrollable),
    );
    ScrollStartNotification(
      metrics: _metrics(0),
      context: context,
      dragDetails: DragStartDetails(),
    ).dispatch(context);
    ScrollUpdateNotification(
      metrics: _metrics(-30),
      context: context,
      scrollDelta: -30,
    ).dispatch(context);
    ScrollUpdateNotification(
      metrics: _metrics(-10),
      context: context,
      scrollDelta: 20,
    ).dispatch(context);
    ScrollUpdateNotification(
      metrics: _metrics(0),
      context: context,
      scrollDelta: 10,
    ).dispatch(context);
    expect(calls, 0);
    ScrollEndNotification(
      metrics: _metrics(0),
      context: context,
    ).dispatch(context);
    await tester.pumpAndSettle();
  });

  testWidgets('requests once per user scroll', (tester) async {
    var calls = 0;
    await _pumpPagination(tester, () => calls++);
    final context = tester.element(
      find.byKey(AskConversationListKey.scrollable),
    );
    void start() => ScrollStartNotification(
      metrics: _metrics(20),
      context: context,
      dragDetails: DragStartDetails(),
    ).dispatch(context);
    void update() => ScrollUpdateNotification(
      metrics: _metrics(40),
      context: context,
      scrollDelta: 10,
      dragDetails: DragUpdateDetails(globalPosition: Offset.zero),
    ).dispatch(context);
    start();
    update();
    update();
    update();
    expect(calls, 1);
    ScrollEndNotification(
      metrics: _metrics(40),
      context: context,
    ).dispatch(context);
    start();
    update();
    expect(calls, 2);
    await tester.pumpAndSettle();
  });

  testWidgets('programmatic scrolling does not request another page', (
    tester,
  ) async {
    var calls = 0;
    await _pumpPagination(tester, () => calls++);
    final context = tester.element(
      find.byKey(AskConversationListKey.scrollable),
    );
    ScrollStartNotification(
      metrics: _metrics(20),
      context: context,
    ).dispatch(context);
    ScrollUpdateNotification(
      metrics: _metrics(40),
      context: context,
      scrollDelta: 20,
    ).dispatch(context);
    expect(calls, 0);
  });

  testWidgets('shows the app circular progress during pull to refresh', (
    tester,
  ) async {
    final refreshCompleter = Completer<void>();
    var loadMoreCalls = 0;
    var refreshCalls = 0;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RefreshWrapper(
              onRefresh: () {
                refreshCalls++;
                return refreshCompleter.future;
              },
              onLoadMore: () => loadMoreCalls++,
              isLoadingMore: false,
              child: ListView.builder(
                key: AskConversationListKey.scrollable,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                itemCount: 1,
                itemBuilder: (_, _) => const SizedBox(height: 100),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);

    await tester.drag(
      find.byKey(AskConversationListKey.scrollable),
      const Offset(0, 300),
    );
    await tester.pump();

    final indicatorFinder = find.byKey(RefreshWrapperKey.indicator);
    expect(indicatorFinder, findsOneWidget);
    final indicator = tester.widget<AppCircularPropgress>(indicatorFinder);
    expect(indicator.size, 20);
    expect(indicator.progress, isNull);

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(refreshCalls, 1);
    expect(loadMoreCalls, 0);

    refreshCompleter.complete();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);
    expect(loadMoreCalls, 0);
  });
}

FixedScrollMetrics _metrics(double pixels) => FixedScrollMetrics(
  minScrollExtent: 0,
  maxScrollExtent: 100,
  pixels: pixels,
  viewportDimension: 600,
  axisDirection: AxisDirection.down,
  devicePixelRatio: 1,
);

Future<void> _pumpPagination(
  WidgetTester tester,
  VoidCallback onLoadMore, {
  bool canLoadMore = true,
  bool isLoadingMore = false,
}) => tester.pumpWidget(
  ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: RefreshWrapper(
          onRefresh: () async {},
          onLoadMore: onLoadMore,
          isLoadingMore: isLoadingMore,
          canLoadMore: canLoadMore,
          child: const SizedBox.expand(key: AskConversationListKey.scrollable),
        ),
      ),
    ),
  ),
);
