abstract class ApiService {
  Future<T> get<T>(String endpoint);
  Future<T> post<T>(String endpoint, Map<String, dynamic> data);
  Future<T> put<T>(String endpoint, Map<String, dynamic> data);
  Future<T> delete<T>(String endpoint);
}

class ApiServiceImpl implements ApiService {
  final String baseUrl;

  ApiServiceImpl({required this.baseUrl});

  @override
  Future<T> get<T>(String endpoint) async {
    // TODO: Implement HTTP GET request
    throw UnimplementedError();
  }

  @override
  Future<T> post<T>(String endpoint, Map<String, dynamic> data) async {
    // TODO: Implement HTTP POST request
    throw UnimplementedError();
  }

  @override
  Future<T> put<T>(String endpoint, Map<String, dynamic> data) async {
    // TODO: Implement HTTP PUT request
    throw UnimplementedError();
  }

  @override
  Future<T> delete<T>(String endpoint) async {
    // TODO: Implement HTTP DELETE request
    throw UnimplementedError();
  }
}
