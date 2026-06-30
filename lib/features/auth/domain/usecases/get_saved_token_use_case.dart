import '../repositories/auth_repository.dart';

class GetSavedTokenUseCase {
  const GetSavedTokenUseCase(this._repository);

  final AuthRepository _repository;

  Future<String?> call() {
    return _repository.getSavedToken();
  }
}
