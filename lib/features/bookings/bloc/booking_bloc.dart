import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/api_service.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/localization.dart';
import '../data/booking.dart';
import '../data/booking_repository.dart';

typedef BookingMessage = String Function(AppLocalizations strings);

class BookingState {
  const BookingState({
    this.phone,
    this.bookings = const [],
    this.busy = false,
    this.cancelling = false,
    this.showCancellationProgress = false,
    this.submission,
    this.message,
    this.changed = false,
    this.tripDeparted = false,
  });
  final String? phone;
  final List<Booking> bookings;
  final bool busy;
  final bool cancelling;
  final bool showCancellationProgress;
  final BookingRequest? submission;
  final BookingMessage? message;
  final bool changed;
  final bool tripDeparted;
}

sealed class BookingEvent {
  const BookingEvent();
}

final class BookingsRequested extends BookingEvent {
  const BookingsRequested(this.phone);
  final String phone;
}

final class BookingSubmitted extends BookingEvent {
  const BookingSubmitted(this.request);
  final BookingRequest request;
}

final class BookingCancellationRequested extends BookingEvent {
  const BookingCancellationRequested(this.bookingId);
  final String bookingId;
}

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(this._repository) : super(const BookingState()) {
    on<BookingSubmitted>(_submit, transformer: droppable());
    on<BookingsRequested>(_load);
    on<BookingCancellationRequested>(_cancel);
  }

  final BookingRepository _repository;
  // Keep the latest server list intact until cancellation succeeds. A refresh
  // can return a pre-cancellation snapshot even after the mutation completes.
  List<Booking> _results = const [];
  final _pending = <String>{};
  final _pendingAtRefresh = <String>{};
  final _cancelled = <String>{};

  BookingState _snapshot({
    String? phone,
    bool busy = false,
    BookingMessage? message,
    bool changed = false,
    BookingRequest? submission,
    bool tripDeparted = false,
  }) => BookingState(
    phone: phone ?? state.phone,
    bookings: [
      for (final booking in _results)
        if (!booking.cancelled &&
            !_pending.contains(booking.id) &&
            !_cancelled.contains(booking.id))
          booking,
    ],
    cancelling: _pending.isNotEmpty,
    showCancellationProgress: _results.any(
      (booking) =>
          _pending.contains(booking.id) &&
          _pendingAtRefresh.contains(booking.id),
    ),
    busy: busy,
    message: message,
    changed: changed,
    submission: submission,
    tripDeparted: tripDeparted,
  );

  BookingMessage _reason(Object error) =>
      (strings) => error is ApiException
      ? strings.issue(error.issue, available: error.available)
      : strings.tryAgain;

  Future<void> _load(
    BookingsRequested event,
    Emitter<BookingState> emit,
  ) async {
    if (state.busy) return;
    _pendingAtRefresh
      ..clear()
      ..addAll(_pending);
    emit(_snapshot(busy: true));
    try {
      _results = await _repository.getBookings(event.phone);
      emit(_snapshot(phone: event.phone));
    } catch (error) {
      emit(_snapshot(message: _reason(error)));
    }
  }

  Future<void> _submit(
    BookingSubmitted event,
    Emitter<BookingState> emit,
  ) async {
    if (state.busy || _pending.isNotEmpty) return;
    final request = event.request;
    emit(_snapshot(busy: true, submission: request));
    try {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (emit.isDone || isClosed) return;
      final booking = await _repository.createBooking(request);
      _results = [booking];
      emit(
        _snapshot(
          submission: request,
          phone: request.phone,
          message: (strings) => strings.confirmed(booking.id),
          changed: true,
        ),
      );
      if (!isClosed) add(BookingsRequested(request.phone));
    } catch (error) {
      emit(
        _snapshot(
          submission: request,
          tripDeparted: error is TripDepartedException,
          message: _reason(error),
        ),
      );
    }
  }

  Future<void> _cancel(
    BookingCancellationRequested event,
    Emitter<BookingState> emit,
  ) async {
    final id = event.bookingId;
    if ((state.busy && state.submission != null) ||
        !state.bookings.any((b) => b.id == id) ||
        !_pending.add(id)) {
      return;
    }
    // A retry of a failed cancellation starts silently as well.
    _pendingAtRefresh.remove(id);
    emit(_snapshot(busy: state.busy));
    try {
      await _repository.cancelBooking(id);
      _cancelled.add(id);
    } catch (error) {
      _pending.remove(id);
      emit(
        _snapshot(
          busy: state.busy,
          message: (strings) =>
              strings.cancelFailed(id, _reason(error)(strings)),
        ),
      );
      return;
    }
    _pending.remove(id);
    emit(
      _snapshot(
        busy: state.busy,
        message: (strings) => strings.cancelled(id),
        changed: true,
      ),
    );
  }
}
