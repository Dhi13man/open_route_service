part of 'package:open_route_service/src/open_route_service_base.dart';

extension ORSMatrix on OpenRouteService {
  String get _matrixEndpointURL =>
      _endpoint('v2/matrix', hostedPath: 'openrouteservice/v2/matrix');

  /// Returns duration, distance matrix for multiple source, destination points.
  ///
  /// [destinations] and [sources] are a list of [int] indices that represent
  /// which [locations] coordinates need to be considered for destinations and
  /// sources respectively.
  ///
  /// By default a square duration matrix is returned where every point in
  /// locations is paired with each other.
  ///
  /// Information about the endpoint, parameters, response etc. can be found at:
  /// https://playground.heigit.org/#/api-docs/openrouteservice/v2/matrix/%7Bprofile%7D/post
  Future<TimeDistanceMatrix> matrixPost({
    required List<ORSCoordinate> locations,
    List<int>? destinations,
    String? id,
    List<String> metrics = const <String>['duration'],
    List<dynamic>? metricsStrings,
    bool resolveLocations = false,
    List<int>? sources,
    String units = 'm',
    ORSProfile? profileOverride,
  }) async {
    // If a path parameter override is provided, use it.
    final ORSProfile chosenPathParam = profileOverride ?? _defaultProfile;

    // Build the request URL.
    final Uri uri = Uri.parse('$_matrixEndpointURL/${chosenPathParam.name}');

    // Prepare data to be sent.
    final Map<String, dynamic> queryParameters = <String, dynamic>{
      'locations': locations
          .map<List<double>>(
            (ORSCoordinate coordinate) =>
                <double>[coordinate.longitude, coordinate.latitude],
          )
          .toList(),
      'destinations': destinations,
      'id': id,
      'metrics': metrics,
      'metricsStrings': metricsStrings,
      'resolve_locations': resolveLocations,
      'sources': sources,
      'units': units,
    }..removeWhere((String _, dynamic value) => value == null);

    // Fetch the data.
    try {
      final Map<String, dynamic> data =
          await _openRouteServicePost(uri: uri, data: queryParameters);
      return TimeDistanceMatrix.fromJson(data);
    } on FormatException catch (e, trace) {
      throw MatrixORSParsingException(
        uri: uri,
        cause: e,
        causeStackTrace: trace,
      );
    } on TypeError catch (e, trace) {
      throw MatrixORSParsingException(
        uri: uri,
        cause: e,
        causeStackTrace: trace,
      );
    }
  }
}
