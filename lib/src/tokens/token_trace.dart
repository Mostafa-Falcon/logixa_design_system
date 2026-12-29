import 'dart:developer' as developer;

/// Compile-time switch for DevTools timeline spans.
///
/// Off by default so release builds pay nothing; enable with
/// `--dart-define=LX_TIMELINE=true` when profiling.
const bool kLxTimelineEnabled = bool.fromEnvironment('LX_TIMELINE');

/// Runs [body] inside a `dart:developer` timeline span named [name].
///
/// The span is always closed in a `finally` block, so an exception thrown by
/// [body] can never leak an open span into the DevTools timeline.
T lxTrace<T>(String name, T Function() body, {Map<String, Object?>? args}) {
  if (!kLxTimelineEnabled) {
    return body();
  }
  developer.Timeline.startSync(name, arguments: args);
  try {
    return body();
  } finally {
    developer.Timeline.finishSync();
  }
}

/// Async variant of [lxTrace] for `Future`-returning bodies.
///
/// The span stays open across the `await`, so asynchronous work such as
/// token parsing or theme resolution is attributed correctly in DevTools.
Future<T> lxTraceAsync<T>(
  String name,
  Future<T> Function() body, {
  Map<String, Object?>? args,
}) async {
  if (!kLxTimelineEnabled) {
    return body();
  }
  developer.Timeline.startSync(name, arguments: args);
  try {
    return await body();
  } finally {
    developer.Timeline.finishSync();
  }
}
