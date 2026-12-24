import 'package:trip_planner/core/constants/app_strings.dart';

import '../../domain/entities/city.dart';

class CityModel extends City {
  const CityModel({required super.name, required super.imageUrl});

  factory CityModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final imageUrl = json['imageUrl'];
    if (name is! String ||
        name.trim().isEmpty ||
        imageUrl is! String ||
        imageUrl.trim().isEmpty) {
      throw const FormatException(AppStrings.invalidCityFields);
    }
    return CityModel(name: name.trim(), imageUrl: imageUrl.trim());
  }
}
