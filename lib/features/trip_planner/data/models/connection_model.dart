import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/connection.dart';
import 'geo_point_model.dart';

class ConnectionModel extends Connection {
  const ConnectionModel({
    required super.from,
    required super.to,
    required super.price,
    required super.fromCoordinates,
    required super.toCoordinates,
  });

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    final from = json['from'];
    final to = json['to'];
    final price = json['price'];
    final coordinates = json['coordinates'];

    if (from is! String ||
        from.trim().isEmpty ||
        to is! String ||
        to.trim().isEmpty) {
      throw const FormatException(AppStrings.invalidConnectionCities);
    }

    if (price is! num || !price.isFinite || price < 0) {
      throw const FormatException(AppStrings.invalidConnectionPrice);
    }

    if (coordinates is! Map) {
      throw const FormatException(AppStrings.missingConnectionCoordinates);
    }

    final fromCoordinates = coordinates['from'];
    final toCoordinates = coordinates['to'];

    if (fromCoordinates is! Map || toCoordinates is! Map) {
      throw const FormatException(AppStrings.invalidConnectionCoordinates);
    }

    return ConnectionModel(
      from: from.trim(),
      to: to.trim(),
      price: price.toDouble(),
      fromCoordinates: GeoPointModel.fromJson(
        Map<String, dynamic>.from(fromCoordinates),
      ),
      toCoordinates: GeoPointModel.fromJson(
        Map<String, dynamic>.from(toCoordinates),
      ),
    );
  }
}
