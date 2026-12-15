import 'package:either_dart/either.dart';
import 'package:geocoding/geocoding.dart';

import 'package:vehicle_repair_service/core/entities/failure.dart';
import 'package:vehicle_repair_service/features/location/domain/entities/location_model.dart';
import 'package:vehicle_repair_service/core/entities/success.dart';

abstract class BaseLocationRouteRepo {
  Future<Either<Failure, Success>> fetchRouteInfo({
    required double lat,
    required double long,
  });
}

class LocationRouteRepo implements BaseLocationRouteRepo {
  LocationRouteRepo({Geocoding? geocoding})
    : geocoding = geocoding ?? Geocoding();

  final Geocoding geocoding;

  @override
  Future<Either<Failure, Success>> fetchRouteInfo({
    required double lat,
    required double long,
  }) async {
    try {
      final placeMark = await geocoding.placemarkFromCoordinates(lat, long);
      if (placeMark.isEmpty) {
        return Left(
          Failure(
            status: LocationRouteStatus.error,
            msg: 'Address not found !!!',
          ),
        );
      }
      final p = placeMark.first;
      final address =
          '${p.name}, ${p.locality}, ${p.administrativeArea}, ${p.country}';
      return Right(
        Success(
          status: LocationRouteStatus.completed,
          msg: 'Address Found !!!',
          result: address,
        ),
      );
    } catch (e) {
      return Left(
        Failure(msg: 'No Routes Found !!!', status: LocationRouteStatus.error),
      );
    }
  }
}
