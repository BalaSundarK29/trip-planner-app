import 'package:equatable/equatable.dart';

class City extends Equatable {
  const City({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  @override
  List<Object?> get props => [name, imageUrl];
}
