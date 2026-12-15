import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:vehicle_repair_service/core/services/dio_service.dart';
import 'package:vehicle_repair_service/features/notification/domain/entities/notification_entity/notification_entity.dart';

import 'package:vehicle_repair_service/core/services/api_utils.dart';
import 'package:vehicle_repair_service/core/entities/failure.dart';
import 'package:vehicle_repair_service/core/entities/success.dart';

abstract class BaseNotificationRepo {
  Future<Either<Failure, Success>> fetchNotification({
    required String url,
    Map<String, String>? header,
    Map<String, dynamic>? body,
  });
}

class NotificationRepository extends BaseNotificationRepo {
  NotificationRepository();

  @override
  Future<Either<Failure, Success>> fetchNotification({
    required String url,
    Map<String, String>? header,
    Map<String, dynamic>? body,
  }) async {
    try {
      final resp = await DioService.post(
        url,
        options: Options(headers: header),
        data: body,
      );
      final result = NotificationEntity.fromJson(asJsonMap(resp.data));

      switch (resp.statusCode) {
        case 200:
          if (result.status == false) {
            return Left(
              Failure(status: NotificationStatus.error, msg: result.msg),
            );
          }
          return Right(
            Success(
              status: NotificationStatus.completed,
              msg: result.msg,
              result: result.result ?? const [],
            ),
          );
        default:
          return Left(
            Failure(status: NotificationStatus.error, msg: result.msg),
          );
      }
    } on FormatException catch (e) {
      log('message=>$e');
      return Left(
        Failure(status: NotificationStatus.error, msg: 'Format Exception'),
      );
    } on CertificateException catch (e) {
      log('message=>$e');
      return Left(
        Failure(status: NotificationStatus.error, msg: 'Certificate Exception'),
      );
    } on SocketException catch (e) {
      log('message=>$e');
      return Left(
        Failure(status: NotificationStatus.error, msg: 'Socket Exception'),
      );
    } on DioException catch (e) {
      log(e.message.toString());
      return Left(
        Failure(
          status: NotificationStatus.error,
          msg: 'Something Went Wrong $e!!!',
        ),
      );
    } catch (e) {
      log('message=>$e');
      return Left(
        Failure(
          status: NotificationStatus.error,
          msg: 'Internal Server Error !!!',
        ),
      );
    }
  }
}
