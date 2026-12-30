import 'package:equatable/equatable.dart';

import '../../domain/entities/assistant_connection_snapshot.dart';

class ConnectionStatusState extends Equatable {
  const ConnectionStatusState({
    this.isLoading = false,
    this.snapshot,
    this.errorMessage,
  });

  final bool isLoading;
  final AssistantConnectionSnapshot? snapshot;
  final String? errorMessage;

  ConnectionStatusState copyWith({
    bool? isLoading,
    AssistantConnectionSnapshot? snapshot,
    Object? errorMessage = _sentinel,
  }) {
    return ConnectionStatusState(
      isLoading: isLoading ?? this.isLoading,
      snapshot: snapshot ?? this.snapshot,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _sentinel = Object();

  @override
  List<Object?> get props => [isLoading, snapshot, errorMessage];
}
