import 'dart:convert';

import 'package:dio/dio.dart';

/// Answers requests without a network: each test says what the API returns.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.respond);

  /// Status code and JSON body for a request.
  (int, Object?) Function(RequestOptions request) respond;

  final requests = <RequestOptions>[];

  /// Requests to [path], in order.
  List<RequestOptions> to(String path) =>
      requests.where((r) => r.path == path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The adapter fails as if there were no network.
Never offline(RequestOptions request) => throw DioException.connectionError(
  requestOptions: request,
  reason: 'offline',
);
