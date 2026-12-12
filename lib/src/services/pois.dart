part of 'package:open_route_service/src/open_route_service_base.dart';

extension ORSPois on OpenRouteService {
  String get _poisEndpointURL =>
      _endpoint('pois', hostedPath: 'openpoiservice/v0/pois');

  /// Fetches the information about the Points of Interest (POI) in the area
  /// surrounding a geometry which can either be a bounding box, polygon
  /// or buffered linestring or point.
  ///
  /// [request] should be 'pois', 'stats' or 'list'. Throws an [ArgumentError]
  /// otherwise.
  ///
  /// The [geometry] object is a geojson or a bounding box object,
  /// optionally buffered.
  ///
  /// The [filters] are Filters in terms of osm_tags which should be applied
  /// to the query.
  ///
  /// Information about the endpoint, parameters, response etc. can be found at:
  /// https://playground.heigit.org/#/api-docs/openpoiservice/v0/pois/post
  Future<PoisData> poisDataPost({
    required String request,
    Object? geometry,
    Object? filters,
    int? limit,
    String? sortBy,
  }) async {
    // Validate [request]
    if (request != 'pois' && request != 'stats' && request != 'list') {
      throw ArgumentError.value(
        request,
        'request',
        'Must be one of "pois", "stats" or "list"',
      );
    }

    // Build the request URL.
    final Uri uri = Uri.parse(_poisEndpointURL);

    // Prepare data to be sent.
    final Map<String, dynamic> queryParameters = <String, dynamic>{
      'request': request,
      'geometry': geometry,
      'filters': filters,
      'limit': limit,
      'sortBy': sortBy,
    }..removeWhere((String _, dynamic value) => value == null);

    // Fetch the data and parse it.
    final dynamic data =
        await _openRouteServicePost(uri: uri, data: queryParameters);

    if (data is Map && data.isEmpty) {
      throw PoisEmptyORSParsingException(uri: uri);
    } else if (data is List) {
      return PoisData.fromJson(data.first);
    } else {
      return PoisData.fromJson(data);
    }
  }
}
