import '../models.dart';
import 'api_sports_repository.dart';
import 'demo_repository.dart';

/// Fuente de datos de la app. Hay dos implementaciones:
/// - [DemoRepository]: datos de demostración que avanzan solos (sin internet).
/// - [ApiSportsRepository]: datos reales de API-Sports.
abstract class SportsRepository {
  bool get isDemo;
  Future<List<FootballMatch>> football();
  Future<List<BasketballGame>> basketball();
  Future<F1Data> formula1();

  /// Carga eventos y estadísticas de un partido (la demo ya los trae).
  Future<void> loadMatchDetails(FootballMatch m) async {}

  /// La clave se pasa al compilar, nunca se escribe en el código:
  /// flutter run --dart-define=API_SPORTS_KEY=tu_clave
  static SportsRepository create() {
    const key = String.fromEnvironment('API_SPORTS_KEY');
    return key.isEmpty ? DemoRepository() : ApiSportsRepository(key);
  }
}
