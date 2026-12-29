import 'package:open_route_service/open_route_service.dart';

/// A class that encapsulates the matrix of travel times between sources and
/// destinations.
///
/// Includes the travel time [durations] between each pair of points, the
/// [destinations] and the [sources].
///
/// https://openrouteservice.org/dev/#/api-docs/matrix
class TimeDistanceMatrix {
  const TimeDistanceMatrix({
    required this.durations,
    required this.distances,
    required this.destinations,
    required this.sources,
    this.metadata,
  });

  /// Generate a [TimeDistanceMatrix] of travel times between the sources and
  /// destinations from a [Map] having keys 'durations', 'destinations',
  /// and 'sources'.
  factory TimeDistanceMatrix.fromJson(Map<String, dynamic> json) =>
      TimeDistanceMatrix(
        durations: ((json['durations'] as List<dynamic>?) ?? <dynamic>[])
            .map<List<double>>(
              (dynamic duration) => (duration as List<dynamic>)
                  .map<double>((dynamic d) => d as double)
                  .toList(),
            )
            .toList(),
        distances: ((json['distances'] as List<dynamic>?) ?? <dynamic>[])
            .map<List<double>>(
              (dynamic duration) => (duration as List<dynamic>)
                  .map<double>((dynamic d) => d as double)
                  .toList(),
            )
            .toList(),
        destinations: ((json['destinations'] as List<dynamic>?) ?? <dynamic>[])
            .map<TimeDistanceMatrixLocation>(
              (dynamic destination) =>
                  TimeDistanceMatrixLocation.fromJson(destination),
            )
            .toList(),
        sources: ((json['sources'] as List<dynamic>?) ?? <dynamic>[])
            .map<TimeDistanceMatrixLocation>(
                (dynamic source) => TimeDistanceMatrixLocation.fromJson(source))
            .toList(),
        metadata: json['metadata'] == null
            ? null
            : ORSMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      );

  /// The travel times of the Matrix Routes
  final List<List<double>> durations;

  /// The destinations of the Matrix Routes
  final List<List<double>> distances;

  /// The destination values of the Matrix.
  final List<TimeDistanceMatrixLocation> destinations;

  /// The source values of the Matrix.
  final List<TimeDistanceMatrixLocation> sources;

  /// Request and service information.
  final ORSMetadata? metadata;

  /// Converts the [TimeDistanceMatrix] to a [Map] having [String] keys
  /// 'distances', 'durations', 'destinations', and 'sources'.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'distances': distances,
        'durations': durations,
        'destinations': destinations
            .map<Map<String, dynamic>>(
                (TimeDistanceMatrixLocation e) => e.toJson())
            .toList(),
        'sources': sources
            .map<Map<String, dynamic>>(
                (TimeDistanceMatrixLocation e) => e.toJson())
            .toList(),
        if (metadata != null) 'metadata': metadata!.toJson(),
      };

  @override
  String toString() => toJson().toString();

  @override
  bool operator ==(Object other) =>
      other is TimeDistanceMatrix &&
      distances == other.distances &&
      destinations == other.destinations &&
      sources == other.sources &&
      durations == other.durations;

  @override
  int get hashCode => toJson().hashCode;
}

/// A class that denotes a source or destination location data in a Matrix.
///
/// Includes the [snappedDistance] and [location], the [ORSCoordinate]
/// of the location.
class TimeDistanceMatrixLocation {
  const TimeDistanceMatrixLocation(
      {required this.snappedDistance, required this.location});

  /// Generates a [TimeDistanceMatrixLocation] from a [Map] containing
  /// `snapped_distance` and `location`, with longitude before latitude.
  factory TimeDistanceMatrixLocation.fromJson(Map<String, dynamic> json) =>
      TimeDistanceMatrixLocation(
        snappedDistance: json['snapped_distance'],
        location: ORSCoordinate.fromList(json['location'] as List<dynamic>),
      );

  /// The snapped distance of the location.
  final double snappedDistance;

  /// The coordinate of the location.
  final ORSCoordinate location;

  /// Generates a [Map] containing `snapped_distance` and `location`, with the
  /// coordinate encoded as a longitude-latitude [List] of [double] values.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'snapped_distance': snappedDistance,
        'location': <double>[location.longitude, location.latitude],
      };

  @override
  String toString() => toJson().toString();

  @override
  bool operator ==(Object other) =>
      other is TimeDistanceMatrixLocation &&
      other.snappedDistance == snappedDistance &&
      other.location == location;

  @override
  int get hashCode => snappedDistance.hashCode ^ location.hashCode;
}
