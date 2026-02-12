import 'package:grpc/grpc.dart';

/// gRPC client service that manages the connection to the Rust backend server.
///
/// This service handles channel creation, lifecycle management, and provides
/// a clean interface for other services to make RPC calls. When proto-generated
/// stubs are available (in lib/generated/), replace the raw channel usage with
/// the typed client stubs.
class GrpcService {
  static const String _defaultHost = 'localhost';
  static const int _defaultPort = 50051;

  late final ClientChannel _channel;
  bool _isConnected = false;

  final String host;
  final int port;

  GrpcService({
    this.host = _defaultHost,
    this.port = _defaultPort,
  });

  /// Initialize the gRPC channel. Call this once at app startup.
  void connect() {
    _channel = ClientChannel(
      host,
      port: port,
      options: const ChannelOptions(
        credentials: ChannelCredentials.insecure(),
        connectionTimeout: Duration(seconds: 10),
        idleTimeout: Duration(minutes: 5),
      ),
    );
    _isConnected = true;
  }

  /// Get the underlying channel for use with generated client stubs.
  ///
  /// Usage with generated stubs:
  /// ```dart
  /// final client = RecipeServiceClient(grpcService.channel);
  /// final response = await client.listRecipes(ListRecipesRequest());
  /// ```
  ClientChannel get channel {
    if (!_isConnected) {
      throw StateError(
        'GrpcService is not connected. Call connect() first.',
      );
    }
    return _channel;
  }

  /// Check if the service is currently connected.
  bool get isConnected => _isConnected;

  /// Make a unary call using the raw channel. This is a convenience method
  /// for use before proto-generated stubs are available.
  Future<T> unaryCall<T>({
    required String serviceName,
    required String methodName,
    required List<int> requestBytes,
    required T Function(List<int>) responseDeserializer,
  }) async {
    if (!_isConnected) {
      throw StateError(
        'GrpcService is not connected. Call connect() first.',
      );
    }

    final method = ClientMethod<List<int>, List<int>>(
      '/$serviceName/$methodName',
      (req) => req,
      (resp) => resp,
    );

    final response = await _channel.createCall(
      method,
      Stream.value(requestBytes),
      CallOptions(),
    ).response.first;

    return responseDeserializer(response);
  }

  /// Gracefully shut down the gRPC channel. Call this on app dispose.
  Future<void> shutdown() async {
    if (_isConnected) {
      await _channel.shutdown();
      _isConnected = false;
    }
  }

  /// Terminate the channel immediately.
  Future<void> terminate() async {
    if (_isConnected) {
      await _channel.terminate();
      _isConnected = false;
    }
  }

  /// Check server health / connectivity by attempting to establish a connection.
  Future<bool> checkHealth() async {
    try {
      if (!_isConnected) return false;
      // Attempt a simple connectivity check
      final state = _channel.getConnection();
      await state;
      return true;
    } catch (e) {
      return false;
    }
  }
}
