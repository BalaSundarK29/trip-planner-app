import 'package:equatable/equatable.dart';

import 'geo_point.dart';

class Connection extends Equatable {
  const Connection({
    required this.from,
    required this.to,
    required this.price,
    required this.fromCoordinates,
    required this.toCoordinates,
  });

  final String from;
  final String to;
  final double price;
  final GeoPoint fromCoordinates;
  final GeoPoint toCoordinates;

  @override
  List<Object?> get props => [from, to, price, fromCoordinates, toCoordinates];
}
