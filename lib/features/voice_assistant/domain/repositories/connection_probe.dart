import '../entities/assistant_connection_snapshot.dart';

/// Reads non-sensitive connection diagnostics for the status screen.
abstract class ConnectionProbe {
  Future<AssistantConnectionSnapshot> read();
}
