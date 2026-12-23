import 'package:flutter_bloc/flutter_bloc.dart';

enum SplashStatus { waiting, ready }

final class SplashStarted {
  const SplashStarted();
}

class SplashBloc extends Bloc<SplashStarted, SplashStatus> {
  SplashBloc() : super(SplashStatus.waiting) {
    on<SplashStarted>((event, emit) async {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!emit.isDone) emit(SplashStatus.ready);
    });
  }
}
