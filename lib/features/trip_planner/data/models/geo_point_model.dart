import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/geo_point.dart';

class GeoPointModel extends GeoPoint {
  const GeoPointModel({required super.latitude, required super.longitude});

  factory GeoPointModel.fromJson(Map<String, dynamic> json) {
    final lat = json['lat'];
    final long = json['long'];

    if (lat is! num ||
        long is! num ||
        !lat.isFinite ||
        !long.isFinite ||
        lat < -90 ||
        lat > 90 ||
        long < -180 ||
        long > 180) {
      throw const FormatException(AppStrings.invalidCoordinates);
    }

    return GeoPointModel(latitude: lat.toDouble(), longitude: long.toDouble());
  }
}
