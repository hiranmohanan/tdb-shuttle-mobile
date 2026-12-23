import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/features/bookings/bloc/booking_bloc.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking_repository.dart';

class _CountingApi extends MockApiService {
  _CountingApi() : super(now: () => DateTime(2030));

  final submissions = <String>[];

  @override
  Future<Booking> createBooking(BookingRequest request) {
    submissions.add(request.name);
    return super.createBooking(request);
  }
}

void main() {
  test(
    'BookingSubmitted keeps the first request until the API completes',
    () => fakeAsync((clock) {
      final api = _CountingApi();
      late String tripId;
      api
          .getTrips('1', DateTime(2030, 1, 2))
          .then((trips) => tripId = trips.first.id);
      clock.elapse(api.delay);
      final bloc = BookingBloc(BookingRepository(api));

      void submit(String name) => bloc.add(
        BookingSubmitted(
          BookingRequest(
            tripId: tripId,
            name: name,
            phone: '+919876543210',
            seats: 1,
          ),
        ),
      );

      submit('Anu');
      submit('Binu');
      clock.flushMicrotasks();
      expect(bloc.state.busy, isTrue);
      clock.elapse(const Duration(milliseconds: 1999));
      expect(api.submissions, isEmpty);
      submit('Chitra');
      clock.elapse(const Duration(milliseconds: 1));
      expect(api.submissions, ['Anu']);
      submit('Deepa');
      clock.flushMicrotasks();
      clock.elapse(api.delay);
      clock.elapse(api.delay);
      expect(bloc.state.busy, isFalse);
      expect(bloc.state.bookings.single.request.name, 'Anu');

      submit('Esha');
      clock.flushMicrotasks();
      clock.elapse(const Duration(seconds: 2));
      clock.elapse(api.delay);
      clock.elapse(api.delay);
      expect(api.submissions, ['Anu', 'Esha']);
      expect(bloc.state.bookings, hasLength(2));
      bloc.close();
      clock.flushMicrotasks();
    }),
  );
}
