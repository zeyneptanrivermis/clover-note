abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Sunucu hatası oluştu.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Yerel veri hatası oluştu.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'İnternet bağlantınızı kontrol edin.']);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}








