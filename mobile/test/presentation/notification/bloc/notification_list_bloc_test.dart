import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/presentation/notification/bloc/notification_list_bloc.dart';
import '../../../support/notification_repository_test_stubs.dart';

void main() {
  test('loads the first page of the feed', () async {
    final bloc = NotificationListBloc(
      _Repository(
        pages: [
          _page(['a', 'b']),
        ],
      ),
    );
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);

    expect(bloc.state.notifications.map((n) => n.id), ['a', 'b']);
    expect(bloc.state.hasNextPage, isFalse);
  });

  test('surfaces a failure when the feed request fails', () async {
    final bloc = NotificationListBloc(_Repository.error());
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isFailure);

    expect(bloc.state.error, isNotNull);
    expect(bloc.state.notifications, isEmpty);
  });

  test('appends the next page without duplicating known ids', () async {
    final repository = _Repository(
      pages: [
        _page(['a', 'b'], hasNextPage: true),
        _page(['b', 'c']),
      ],
    );
    final bloc = NotificationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    bloc.add(const NotificationListEvent.loadMoreRequested());
    await bloc.stream.firstWhere((state) => !state.isLoadingMore);

    expect(bloc.state.notifications.map((n) => n.id), ['a', 'b', 'c']);
    expect(repository.requestedPages, [1, 2]);
  });

  test('ignores a load-more request when no further page exists', () async {
    final repository = _Repository(
      pages: [
        _page(['a']),
      ],
    );
    final bloc = NotificationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    bloc.add(const NotificationListEvent.loadMoreRequested());
    await Future<void>.delayed(Duration.zero);

    expect(repository.requestedPages, [1]);
  });

  test('marks a notification read and clears its unread state', () async {
    final repository = _Repository(
      pages: [
        _page(['a', 'b'], unread: true),
      ],
    );
    final bloc = NotificationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    bloc.add(const NotificationListEvent.readRequested('a'));
    await bloc.stream.firstWhere(
      (state) => state.notifications.first.readAt != null,
    );

    expect(repository.markedRead, ['a']);
    expect(bloc.state.notifications.last.readAt, isNull);
  });

  test('keeps the item unread when the read request fails', () async {
    final repository = _Repository(
      pages: [
        _page(['a'], unread: true),
      ],
      markReadFails: true,
    );
    final bloc = NotificationListBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const NotificationListEvent.started());
    await bloc.stream.firstWhere((state) => state.status.isSuccess);
    bloc.add(const NotificationListEvent.readRequested('a'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.notifications.single.readAt, isNull);
  });
}

NotificationPageEntity _page(
  List<String> ids, {
  bool hasNextPage = false,
  bool unread = false,
}) => NotificationPageEntity(
  notifications: [
    for (final id in ids)
      NotificationEntity(
        id: id,
        type: NotificationType.unknown,
        title: 'Title $id',
        body: 'Body $id',
        createdAt: DateTime.utc(2026, 9, 19),
        readAt: unread ? null : DateTime.utc(2026, 9, 19),
      ),
  ],
  hasNextPage: hasNextPage,
);

final class _Repository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  _Repository({required this.pages, this.markReadFails = false})
    : _error = null;
  _Repository.error()
    : pages = const [],
      markReadFails = false,
      _error = const AppFailure(AppFailureReason.network);

  final List<NotificationPageEntity> pages;
  final AppFailure? _error;
  final bool markReadFails;
  final requestedPages = <int>[];
  final markedRead = <String>[];

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async {
    if (_error case final error?) throw error;
    requestedPages.add(page);
    return pages[page - 1];
  }

  @override
  Future<void> markRead(String notificationId) async {
    if (markReadFails) {
      throw const AppFailure(AppFailureReason.network);
    }
    markedRead.add(notificationId);
  }
}
