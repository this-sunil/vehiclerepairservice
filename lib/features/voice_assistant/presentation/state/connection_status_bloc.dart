import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/connection_probe.dart';
import 'connection_status_event.dart';
import 'connection_status_state.dart';

class ConnectionStatusBloc
    extends Bloc<ConnectionStatusEvent, ConnectionStatusState> {
  ConnectionStatusBloc(this._probe)
    : super(const ConnectionStatusState(isLoading: true)) {
    on<ConnectionStatusStarted>(_onStarted);
    on<ConnectionStatusRefreshed>(_onRefreshed);
  }

  final ConnectionProbe _probe;

  Future<void> _onStarted(
    ConnectionStatusStarted event,
    Emitter<ConnectionStatusState> emit,
  ) async {
    await _read(emit);
  }

  Future<void> _onRefreshed(
    ConnectionStatusRefreshed event,
    Emitter<ConnectionStatusState> emit,
  ) async {
    await _read(emit);
  }

  Future<void> _read(Emitter<ConnectionStatusState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final snapshot = await _probe.read();
      emit(
        ConnectionStatusState(
          isLoading: false,
          snapshot: snapshot,
          errorMessage: snapshot.configurationIssue,
        ),
      );
    } catch (_) {
      emit(
        ConnectionStatusState(
          isLoading: false,
          errorMessage: 'Connection diagnostics could not be read.',
        ),
      );
    }
  }
}
