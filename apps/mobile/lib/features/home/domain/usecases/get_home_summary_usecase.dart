import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';

class GetHomeSummaryUseCase {
  final HomeRepository _repository;

  GetHomeSummaryUseCase(this._repository);

  Future<HomeSummary> call() async {
    return await _repository.getHomeSummary();
  }
}
