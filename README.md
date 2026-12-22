# Sports Live Scores

App de resultados deportivos en vivo hecha con Flutter: fútbol, básquet (NBA) y Fórmula 1.

Empezó en 2024 como prueba de concepto para la materia Desarrollo de Software (UTN) y en 2026 la rehice con un diseño nuevo, partidos que avanzan en vivo y una fuente de datos intercambiable.

![Sports Live Scores](docs/captura.jpg)

## Qué hace

- **Fútbol:** partidos del día agrupados por liga, filtro de partidos en vivo y detalle de cada partido con incidencias (goles, tarjetas y cambios) y estadísticas.
- **Básquet (NBA):** marcador en vivo, cuarto y reloj, con los puntos de cada cuarto.
- **Fórmula 1:** próxima carrera, campeonato de pilotos y últimos resultados.

## Fuentes de datos

La app tiene dos fuentes de datos detrás de la misma interfaz (`SportsRepository`):

- **Demo** (por defecto): datos de demostración que avanzan solos, sin internet ni claves. Los equipos son reales; los jugadores, los eventos, las estadísticas y los escudos son inventados.
- **API-Sports**: datos reales de fútbol, NBA y Fórmula 1. La clave se pasa al compilar y no queda en el código:

```bash
flutter run --dart-define=API_SPORTS_KEY=tu_clave
```

## Cómo correrla

```bash
flutter pub get
flutter run -d chrome    # o un emulador / celular
flutter test
```

## Estructura

```
lib/
  models.dart                  Equipos, partidos, eventos, pilotos y carreras
  data/
    repository.dart            Interfaz y elección de la fuente de datos
    demo_repository.dart       Datos de demostración
    api_sports_repository.dart Datos de API-Sports
  state/scores_provider.dart   Estado (Provider) y simulación del vivo
  ui/                          Pantallas de fútbol, básquet y F1, tema y widgets
test/                          Tests de la simulación
```
