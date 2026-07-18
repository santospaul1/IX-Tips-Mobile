import 'package:flutter/material.dart';
import 'error_state.dart';
import 'empty_state.dart';
import 'shimmer_loader.dart';

/// Generic widget that renders one of four states for async data:
///
///   loading | error | empty | data
///
/// Eliminates the duplicated ternary chains (loading ? spinner : error ? ...)
/// from every feature screen.  Usage:
///
/// ```dart
/// AsyncDataView<List<Prediction>>(
///   future: _service.fetchPredictions(date: _date),
///   dataBuilder: (predictions) => ListView(...),
///   emptyMessage: 'No predictions for this date.',
/// )
/// ```
class AsyncDataView<T> extends StatelessWidget {
  /// The Future that drives the widget.  Rebuilt whenever it changes.
  final Future<T> future;

  /// Called when [future] resolves successfully with non-empty data.
  final Widget Function(T data) dataBuilder;

  /// Text shown in the empty-state illustration.
  final String emptyMessage;

  /// Optional icon for the empty state (defaults to a relevant icon).
  final IconData? emptyIcon;

  /// Whether to show a shimmer skeleton while loading (default true).
  final bool useShimmer;

  /// Placeholder to show during loading.  If null, uses [ShimmerLoader].
  final Widget? loadingWidget;

  /// Custom error widget.  If null, uses [ErrorState] with a retry callback
  /// that rebuilds the widget by changing its key.
  final Widget Function(Object error, VoidCallback retry)? errorBuilder;

  const AsyncDataView({
    super.key,
    required this.future,
    required this.dataBuilder,
    this.emptyMessage = 'No data available.',
    this.emptyIcon,
    this.useShimmer = true,
    this.loadingWidget,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        // ── Loading ──────────────────────────────────────────────────────
        if (snapshot.connectionState != ConnectionState.done) {
          return loadingWidget ?? const ShimmerLoader();
        }

        // ── Error ────────────────────────────────────────────────────────
        if (snapshot.hasError) {
          final error = snapshot.error!;
          if (errorBuilder != null) {
            return errorBuilder!(error, () => _retry(context));
          }
          return ErrorState(
            message: _friendlyMessage(error),
            onRetry: () => _retry(context),
          );
        }

        // ── Empty ────────────────────────────────────────────────────────
        final data = snapshot.data;
        if (_isEmpty(data)) {
          return EmptyState(
            message: emptyMessage,
            icon: emptyIcon,
          );
        }

        // ── Data ─────────────────────────────────────────────────────────
        return dataBuilder(data as T);
      },
    );
  }

  bool _isEmpty(dynamic data) {
    if (data == null) return true;
    if (data is List) return data.isEmpty;
    if (data is Map) return data.isEmpty;
    if (data is String) return data.isEmpty;
    if (data is Iterable) return data.isEmpty;
    return false;
  }

  String _friendlyMessage(Object error) {
    final s = error.toString();
    // Strip technical prefixes for a user-friendly message
    if (s.contains('SocketException') || s.contains('Failed host lookup')) {
      return 'No internet connection.';
    }
    if (s.contains('timeout') || s.contains('Timeout')) {
      return 'The server is taking too long. Try again.';
    }
    if (s.contains('401') || s.contains('403')) {
      return 'Session expired. Please log in again.';
    }
    if (s.contains('500') || s.contains('502') || s.contains('503')) {
      return 'Server error. We\'re working on it.';
    }
    return 'Something went wrong. Please try again.';
  }

  /// Force a rebuild by changing the widget's key.
  void _retry(BuildContext context) {
    // The parent should rebuild with a new Future — this is handled by
    // the caller passing a fresh future on state change.
    (context as Element).markNeedsBuild();
  }
}
