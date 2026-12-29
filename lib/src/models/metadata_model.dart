/// Information about a request and the service which answered it, as sent in
/// the `metadata` object of Directions, Isochrones and Matrix responses.
///
/// Every field is optional. A field missing from the response stays `null` and
/// is left out of [toJson].
class ORSMetadata {
  const ORSMetadata({
    this.id,
    this.attribution,
    this.service,
    this.timestamp,
    this.query,
    this.engine,
    this.systemMessage,
  });

  /// Generates an [ORSMetadata] from the `metadata` object of a response.
  factory ORSMetadata.fromJson(Map<String, dynamic> json) => ORSMetadata(
        id: json['id'] as String?,
        attribution: json['attribution'] as String?,
        service: json['service'] as String?,
        timestamp: json['timestamp'] as int?,
        query: json['query'] as Map<String, dynamic>?,
        engine: json['engine'] == null
            ? null
            : ORSEngineMetadata.fromJson(
                json['engine'] as Map<String, dynamic>,
              ),
        systemMessage: json['system_message'] as String?,
      );

  /// The ID passed in with the request.
  final String? id;

  /// Copyright and attribution information.
  final String? attribution;

  /// The service that was requested, such as 'routing' or 'matrix'.
  final String? service;

  /// Time of the request, in milliseconds since the Unix epoch.
  final int? timestamp;

  /// The request as the service understood it. Its keys vary by service.
  final Map<String, dynamic>? query;

  /// The engine which answered the request.
  final ORSEngineMetadata? engine;

  /// A message configured in the service.
  final String? systemMessage;

  /// Converts the [ORSMetadata] back to the keys the API uses.
  Map<String, dynamic> toJson() => <String, dynamic>{
        if (id != null) 'id': id,
        if (attribution != null) 'attribution': attribution,
        if (service != null) 'service': service,
        if (timestamp != null) 'timestamp': timestamp,
        if (query != null) 'query': query,
        if (engine != null) 'engine': engine!.toJson(),
        if (systemMessage != null) 'system_message': systemMessage,
      };

  @override
  String toString() => toJson().toString();
}

/// The openrouteservice engine details inside an [ORSMetadata].
class ORSEngineMetadata {
  const ORSEngineMetadata({
    this.version,
    this.buildDate,
    this.graphDate,
    this.osmDate,
  });

  /// Generates an [ORSEngineMetadata] from the `engine` object of a response.
  factory ORSEngineMetadata.fromJson(Map<String, dynamic> json) =>
      ORSEngineMetadata(
        version: json['version'] as String?,
        buildDate: json['build_date'] as String?,
        graphDate: json['graph_date'] as String?,
        osmDate: json['osm_date'] as String?,
      );

  /// Version of the openrouteservice backend.
  final String? version;

  /// When the service was last updated, as sent by the API.
  final String? buildDate;

  /// When the routing graph was last updated, as sent by the API.
  final String? graphDate;

  /// Timestamp of the OSM data behind the graph, as sent by the API.
  final String? osmDate;

  /// Converts the [ORSEngineMetadata] back to the keys the API uses.
  Map<String, dynamic> toJson() => <String, dynamic>{
        if (version != null) 'version': version,
        if (buildDate != null) 'build_date': buildDate,
        if (graphDate != null) 'graph_date': graphDate,
        if (osmDate != null) 'osm_date': osmDate,
      };

  @override
  String toString() => toJson().toString();
}
