import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../models/prediction_model.dart';

class PredictionsService {
  final _api = ApiClient();

  Future<Map<String, dynamic>> fetchPredictions({
    required String date,
    String? competition,
    int page = 1,
    int pageSize = 50,
  }) async {
    final response = await _api.get(Endpoints.predictions, params: {
      'date': date,
      if (competition != null) 'competition': competition,
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data;
    final predictions = (data['predictions'] as List)
        .map((j) => PredictionModel.fromJson(j))
        .toList();
    return {
      'predictions': predictions,
      'total': data['total'],
      'page': data['page'],
    };
  }

  Future<Map<String, dynamic>> fetchSummary() async {
    final response = await _api.get(Endpoints.summary);
    return Map<String, dynamic>.from(response.data);
  }
}
