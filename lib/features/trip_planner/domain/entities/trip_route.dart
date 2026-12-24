import 'package:equatable/equatable.dart';

import 'connection.dart';

class TripRoute extends Equatable {
  const TripRoute({required this.legs, required this.totalPrice});

  final List<Connection> legs;
  final double totalPrice;

  List<String> get cities {
    if (legs.isEmpty) return const [];
    return [legs.first.from, ...legs.map((leg) => leg.to)];
  }

  @override
  List<Object?> get props => [legs, totalPrice];
}
