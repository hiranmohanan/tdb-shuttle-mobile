import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/api_service.dart';
import '../data/booking.dart';
import '../data/booking_repository.dart';

class BookingState {
  const BookingState({
    this.phone,
    this.bookings = const [],
    this.busy = false,
    this.submission,
    this.message,
    this.changed = false,
    this.tripDeparted = false,
  });
  final String? phone;
  final List<Booking> bookings;
  final bool busy;
  final BookingRequest? submission;
  final String? message;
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
    on<BookingSubmitted>(_onEvent, transformer: droppable());
    on<BookingsRequested>(_onEvent);
    on<BookingCancellationRequested>(_onEvent);
  }

  final BookingRepository _repository;

  Future<void> _onEvent(BookingEvent event, Emitter<BookingState> emit) async {
    if (state.busy) return;
    emit(
      BookingState(
        phone: state.phone,
        bookings: state.bookings,
        busy: true,
        submission: event is BookingSubmitted ? event.request : null,
      ),
    );
    try {
      switch (event) {
        case BookingsRequested(:final phone):
          final bookings = await _repository.getBookings(phone);
          emit(BookingState(phone: phone, bookings: bookings));
        case BookingSubmitted(:final request):
          await Future<void>.delayed(const Duration(seconds: 2));
          if (emit.isDone || isClosed) return;
          final booking = await _repository.createBooking(request);
          emit(
            BookingState(
              submission: request,
              phone: request.phone,
              bookings: [booking],
              message: 'Booking ${booking.id} confirmed.',
              changed: true,
            ),
          );
          if (!isClosed) add(BookingsRequested(request.phone));
        case BookingCancellationRequested(:final bookingId):
          final cancelled = await _repository.cancelBooking(bookingId);
          emit(
            BookingState(
              phone: state.phone,
              bookings: [
                for (final b in state.bookings)
                  b.id == bookingId ? cancelled : b,
              ],
              message: 'Booking $bookingId cancelled. Seats released.',
              changed: true,
            ),
          );
      }
    } catch (error) {
      final reason = error is ApiException
          ? error.message
          : 'Please try again.';
      emit(
        BookingState(
          phone: state.phone,
          bookings: state.bookings,
          submission: event is BookingSubmitted ? event.request : null,
          tripDeparted:
              event is BookingSubmitted && error is TripDepartedException,
          message: event is BookingCancellationRequested
              ? 'Cancellation failed for ${event.bookingId}. $reason'
              : reason,
        ),
      );
    }
  }
}
