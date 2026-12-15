import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:vehicle_repair_service/features/shop/domain/entities/shop_entity/shop_entity.dart';

import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/core/services/dio_service.dart';
import 'package:vehicle_repair_service/core/entities/failure.dart';
import 'package:vehicle_repair_service/core/entities/success.dart';

abstract class BaseSearchShopRepo {
  Future<Either<Failure, Success>> searchByCity({
    required String url,
    Map<String, String>? header,
    required Map<String, dynamic> body,
  });
}

class SearchShopRepo extends BaseSearchShopRepo {
  SearchShopRepo();

  @override
  Future<Either<Failure, Success>> searchByCity({
    required String url,
    Map<String, String>? header,
    required Map<String, dynamic> body,
  }) async {
    try {
      final resp = await DioService.post(
        url,
        options: Options(headers: header),
        data: body,
      );
      final result = ShopEntity.fromJson(asJsonMap(resp.data));

      switch (resp.statusCode) {
        case 200:
          if (result.status == false) {
            return Left(Failure(status: ShopStatus.error, msg: result.msg));
          }
          return Right(
            Success(
              status: ShopStatus.completed,
              msg: result.msg,
              result: result.result ?? const [],
            ),
          );
        default:
          return Left(Failure(status: ShopStatus.error, msg: result.msg));
      }
    } on FormatException catch (e) {
      log('Format Exception=>$e');
      return Left(Failure(status: ShopStatus.error, msg: 'Format Exception'));
    } on SocketException catch (e) {
      log('Socket Exception=>$e');
      return Left(Failure(status: ShopStatus.error, msg: 'Socket Exception'));
    } on CertificateException catch (e) {
      log('Certificate Exception=>$e');
      return Left(
        Failure(status: ShopStatus.error, msg: 'Invalid Certificate'),
      );
    } on HandshakeException catch (e) {
      log('Handshake Exception=>$e');
      return Left(
        Failure(status: ShopStatus.error, msg: 'Handshake Exception'),
      );
    } on DioException catch (e) {
      log(e.message.toString());
      return Left(
        Failure(status: ShopStatus.error, msg: 'Something Went Wrong!!!'),
      );
    } catch (e, stk) {
      log('message=>${stk.toString()}');
      return Left(
        Failure(status: ShopStatus.error, msg: 'Internal Server Error'),
      );
    }
  }
}
