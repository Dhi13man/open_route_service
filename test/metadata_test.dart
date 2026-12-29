import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:open_route_service/open_route_service.dart';
import 'package:test/test.dart';

void main() {
  const Map<String, dynamic> fullMetadata = <String, dynamic>{
    'id': 'request123',
    'attribution': 'openrouteservice.org | OpenStreetMap contributors',
    'service': 'matrix',
    'timestamp': 1632652598861,
    'query': <String, dynamic>{'profile': 'driving-car'},
    'engine': <String, dynamic>{
      'version': '6.6.1',
      'build_date': '2021-07-05T10:57:48Z',
      'graph_date': '2021-09-12T10:05:32Z',
      'osm_date': '2021-09-01T00:00:00Z',
    },
    'system_message': 'A message',
  };
  const Map<String, dynamic> route = <String, dynamic>{
    'summary': <String, dynamic>{'distance': 1.0, 'duration': 2.0},
    'segments': <dynamic>[],
    'bbox': <double>[8.0, 49.0, 8.1, 49.1],
    'geometry': 'abc',
    'way_points': <double>[0.0, 1.0],
  };

  final Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>
      roundTrips =
      <String, Map<String, dynamic> Function(Map<String, dynamic>)>{
    'GeoJsonFeatureCollection': (Map<String, dynamic> extra) =>
        GeoJsonFeatureCollection.fromJson(<String, dynamic>{
          'features': <dynamic>[],
          ...extra,
        }).toJson(),
    'TimeDistanceMatrix': (Map<String, dynamic> extra) =>
        TimeDistanceMatrix.fromJson(extra).toJson(),
    'DirectionRouteData': (Map<String, dynamic> extra) =>
        DirectionRouteData.fromJson(<String, dynamic>{...route, ...extra})
            .toJson(),
  };

  roundTrips.forEach((
    String name,
    Map<String, dynamic> Function(Map<String, dynamic>) roundTrip,
  ) {
    group('$name metadata round trip', () {
      test('keeps every field', () {
        final Map<String, dynamic> result =
            roundTrip(<String, dynamic>{'metadata': fullMetadata});
        expect(result['metadata'], fullMetadata);
      });

      test('keeps missing fields missing', () {
        const Map<String, dynamic> partial = <String, dynamic>{
          'service': 'matrix',
          'engine': <String, dynamic>{'version': '8.0'},
        };
        final Map<String, dynamic> result =
            roundTrip(<String, dynamic>{'metadata': partial});
        expect(result['metadata'], partial);
      });

      test('adds no key when there is no metadata', () {
        expect(
          roundTrip(<String, dynamic>{}).containsKey('metadata'),
          isFalse,
        );
      });
    });
  });

  test('directionsMultiRouteDataPost gives each route the metadata', () async {
    final OpenRouteService service = OpenRouteService(
      apiKey: 'test',
      client: MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, dynamic>{
            'routes': <dynamic>[route, route],
            'metadata': fullMetadata,
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        ),
      ),
    );
    addTearDown(service.close);

    final List<DirectionRouteData> routes =
        await service.directionsMultiRouteDataPost(
      coordinates: const <ORSCoordinate>[
        ORSCoordinate(latitude: 49.0, longitude: 8.0),
        ORSCoordinate(latitude: 49.1, longitude: 8.1),
      ],
    );

    expect(
      routes.map((DirectionRouteData r) => r.metadata?.engine?.version),
      <String>['6.6.1', '6.6.1'],
    );
  });
}
