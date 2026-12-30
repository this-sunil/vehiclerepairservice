import 'package:equatable/equatable.dart';

abstract class ConnectionStatusEvent extends Equatable {
  const ConnectionStatusEvent();

  @override
  List<Object?> get props => [];
}

class ConnectionStatusStarted extends ConnectionStatusEvent {
  const ConnectionStatusStarted();
}

class ConnectionStatusRefreshed extends ConnectionStatusEvent {
  const ConnectionStatusRefreshed();
}
