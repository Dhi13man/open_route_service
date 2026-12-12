import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:open_route_service/open_route_service.dart';
import 'package:test/test.dart';

void main() {
  const ORSCoordinate start = ORSCoordinate(latitude: 49.41, longitude: 8.68);
  const ORSCoordinate end = ORSCoordinate(latitude: 49.42, longitude: 8.69);
  const List<ORSCoordinate> points = <ORSCoordinate>[start, end];

  void check(
    String name,
    String method,
    String hostedPath,
    String proxyPath,
    Future<Object> Function(OpenRouteService) call,
  ) {
    const String hosted = 'https://api.heigit.org';
    const String proxy = 'https://proxy.example/ors';
    for (final (String? baseUrl, String expected) in <(String?, String)>[
      (null, '$hosted$hostedPath'),
      (hosted, '$hosted$hostedPath'),
      ('https://API.HEIGIT.ORG:443/', '$hosted$hostedPath'),
      (proxy, '$proxy$proxyPath'),
      ('$hosted/custom', '$hosted/custom$proxyPath'),
    ]) {
      test('$name on ${baseUrl ?? "default"}', () async {
        final http.ClientException stop =
            http.ClientException('Request captured');
        late http.Request request;
        final MockClient client = MockClient((http.Request captured) async {
          request = captured;
          throw stop;
        });
        final OpenRouteService service = baseUrl == null
            ? OpenRouteService(apiKey: 'test', client: client)
            : OpenRouteService(
                apiKey: 'test', client: client, baseUrl: baseUrl);
        addTearDown(service.close);
        await expectLater(call(service), throwsA(same(stop)));
        expect(request.method, method);
        expect('${request.url.origin}${request.url.path}', expected);
        if (method == 'GET') {
          expect(request.url.queryParameters['api_key'], 'test');
        } else {
          expect(request.headers['Authorization'], 'test');
        }
      });
    }
  }

  check(
    'directionsRouteGeoJsonGet',
    'GET',
    '/openrouteservice/v2/directions/foot-walking',
    '/v2/directions/foot-walking',
    (OpenRouteService s) =>
        s.directionsRouteGeoJsonGet(startCoordinate: start, endCoordinate: end),
  );
  check(
    'directionsRouteCoordsGet',
    'GET',
    '/openrouteservice/v2/directions/foot-walking',
    '/v2/directions/foot-walking',
    (OpenRouteService s) =>
        s.directionsRouteCoordsGet(startCoordinate: start, endCoordinate: end),
  );
  check(
    'directionsMultiRouteGeoJsonPost',
    'POST',
    '/openrouteservice/v2/directions/foot-walking/geojson',
    '/v2/directions/foot-walking/geojson',
    (OpenRouteService s) =>
        s.directionsMultiRouteGeoJsonPost(coordinates: points),
  );
  check(
    'directionsMultiRouteCoordsPost',
    'POST',
    '/openrouteservice/v2/directions/foot-walking/geojson',
    '/v2/directions/foot-walking/geojson',
    (OpenRouteService s) =>
        s.directionsMultiRouteCoordsPost(coordinates: points),
  );
  check(
    'directionsMultiRouteDataPost',
    'POST',
    '/openrouteservice/v2/directions/driving-car',
    '/v2/directions/driving-car',
    (OpenRouteService s) => s.directionsMultiRouteDataPost(
        coordinates: points, profileOverride: ORSProfile.drivingCar),
  );
  check(
    'isochronesPost',
    'POST',
    '/openrouteservice/v2/isochrones/foot-walking',
    '/v2/isochrones/foot-walking',
    (OpenRouteService s) =>
        s.isochronesPost(locations: points, range: <int>[300]),
  );
  check(
    'matrixPost',
    'POST',
    '/openrouteservice/v2/matrix/foot-walking',
    '/v2/matrix/foot-walking',
    (OpenRouteService s) => s.matrixPost(locations: points),
  );
  check(
    'elevationPointGet',
    'GET',
    '/openelevationservice/v0/point',
    '/elevation/point',
    (OpenRouteService s) => s.elevationPointGet(geometry: start),
  );
  check(
    'elevationPointPost',
    'POST',
    '/openelevationservice/v0/point',
    '/elevation/point',
    (OpenRouteService s) => s.elevationPointPost(geometry: start),
  );
  check(
    'elevationLinePost',
    'POST',
    '/openelevationservice/v0/line',
    '/elevation/line',
    (OpenRouteService s) => s.elevationLinePost(
        geometry: <List<double>>[start.toList(), end.toList()],
        formatIn: 'polyline'),
  );
  check(
    'geocodeAutoCompleteGet',
    'GET',
    '/pelias/v1/autocomplete',
    '/geocode/autocomplete',
    (OpenRouteService s) => s.geocodeAutoCompleteGet(text: 'Paris'),
  );
  check(
    'geocodeSearchGet',
    'GET',
    '/pelias/v1/search',
    '/geocode/search',
    (OpenRouteService s) => s.geocodeSearchGet(text: 'Paris'),
  );
  check(
    'geocodeSearchStructuredGet',
    'GET',
    '/pelias/v1/search/structured',
    '/geocode/search/structured',
    (OpenRouteService s) => s.geocodeSearchStructuredGet(locality: 'Paris'),
  );
  check(
    'geocodeReverseGet',
    'GET',
    '/pelias/v1/reverse',
    '/geocode/reverse',
    (OpenRouteService s) => s.geocodeReverseGet(point: start),
  );
  check(
    'poisDataPost',
    'POST',
    '/openpoiservice/v0/pois',
    '/pois',
    (OpenRouteService s) => s.poisDataPost(request: 'list'),
  );
  check(
    'optimizationDataPost',
    'POST',
    '/vroom/v0',
    '/optimization',
    (OpenRouteService s) =>
        s.optimizationDataPost(jobs: <VroomJob>[], vehicles: <VroomVehicle>[]),
  );
}
