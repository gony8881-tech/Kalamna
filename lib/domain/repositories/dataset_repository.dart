import '../entities/dataset_contribution.dart';

abstract interface class DatasetRepository {
  Future<int> saveContribution(DatasetContribution contribution);
  Future<List<DatasetContribution>> getConsentedContributions();
  Future<List<DatasetContribution>> getPendingConsentedContributions();
  Future<void> markAsExported(List<int> ids);
}
