import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_planner/features/trip_planner/domain/entities/trip_route.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({required this.route, super.key});

  final TripRoute route;

  static const double _minLatitude = -85;
  static const double _maxLatitude = 85;
  static const double _minLongitude = -180;
  static const double _maxLongitude = 180;

  bool _isValidCoordinate(double latitude, double longitude) {
    return latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  double _normalizeLongitude(double longitude) {
    var result = longitude;

    while (result > _maxLongitude) {
      result -= 360;
    }

    while (result < _minLongitude) {
      result += 360;
    }

    return result;
  }

  bool _samePoint(LatLng first, LatLng second) {
    const tolerance = 0.000001;

    return (first.latitude - second.latitude).abs() < tolerance &&
        (first.longitude - second.longitude).abs() < tolerance;
  }

  // Build route points in journey order.
  // Consecutive duplicate coordinates are removed.
  List<LatLng> _buildRoutePoints() {
    final points = <LatLng>[];

    void addPoint(double latitude, double longitude) {
      if (!_isValidCoordinate(latitude, longitude)) {
        return;
      }

      final point = LatLng(latitude, _normalizeLongitude(longitude));

      if (points.isEmpty || !_samePoint(points.last, point)) {
        points.add(point);
      }
    }

    for (final leg in route.legs) {
      addPoint(leg.fromCoordinates.latitude, leg.fromCoordinates.longitude);

      addPoint(leg.toCoordinates.latitude, leg.toCoordinates.longitude);
    }

    return points;
  }

  // One marker for each unique latitude/longitude pair.
  List<Marker> _buildMarkers(List<LatLng> routePoints) {
    final uniquePoints = <String, LatLng>{};

    for (final point in routePoints) {
      final key =
          '${point.latitude.toStringAsFixed(6)},'
          '${point.longitude.toStringAsFixed(6)}';

      uniquePoints.putIfAbsent(key, () => point);
    }

    return uniquePoints.values
        .map((point) {
          return Marker(
            point: point,
            width: 36,
            height: 36,
            child: const Icon(Icons.location_on, color: Colors.red, size: 30),
          );
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    if (route.legs.isEmpty) {
      return const SizedBox.shrink();
    }

    final routePoints = _buildRoutePoints();

    if (routePoints.length < 2) {
      return const SizedBox.shrink();
    }

    //final segments = _buildRouteSegments(routePoints);
    final markers = _buildMarkers(routePoints);

    if (routePoints.length < 2 || markers.isEmpty) {
      return const SizedBox.shrink();
    }

    // Use normalized coordinates for bounds.
    // Never pass unwrapped longitudes to LatLngBounds.
    final bounds = LatLngBounds.fromPoints(routePoints);

    return LayoutBuilder(
      builder: (context, constraints) {
        final mapHeight = (constraints.maxWidth * 0.55)
            .clamp(220.0, 320.0)
            .toDouble();

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: mapHeight,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.bounds(
                  bounds: bounds,
                  padding: const EdgeInsets.all(45),
                  maxZoom: 6,
                ),
                minZoom: 1,
                maxZoom: 18,
                cameraConstraint: CameraConstraint.contain(
                  bounds: LatLngBounds(
                    const LatLng(_minLatitude, _minLongitude),
                    const LatLng(_maxLatitude, _maxLongitude),
                  ),
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.tui_trip_planner',
                  maxNativeZoom: 19,
                ),

                PolylineLayer(
                  drawInSingleWorld: true,
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4,
                      color: Colors.blue,
                    ),
                  ],
                ),

                MarkerLayer(markers: markers),
                ExpandableAttributionLayer(
                  expandedBuilder: (context) {
                    return const Text('© OpenStreetMap contributors');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
