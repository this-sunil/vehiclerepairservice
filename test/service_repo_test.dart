import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_repair_service/features/service/data/repositories/service_repository.dart';
import 'package:vehicle_repair_service/shared/widgets/storage.dart';

import 'helpers/live_api_gate.dart';

void main() {
  if (!runLiveApiTests) {
    test(
      'live API tests are disabled',
      () {},
      skip: 'Set --dart-define=RUN_LIVE_API_TESTS=true to enable',
    );
    return;
  }

  late ServiceRepository serviceRepository;
  late String baseUrl;

  setUpAll(() async {
    await dotenv.load(fileName: ".env");
    FlutterSecureStorage.setMockInitialValues({
      'key': "35",
      'token': "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoidXNlciIsImlhdCI6MTc4ODUyNTI2NiwiZXhwIjoxNzg4NTI3MDY2fQ.5oFWIzhoXo2h6NG1lD8yhWzv2SPpEj1RpralNcusv9Y",
    });
    debugPrint("==================================");
    baseUrl = dotenv.env["BASE_URL"].toString();
    debugPrint(baseUrl);
    debugPrint("==================================");
    serviceRepository = ServiceRepository();
  });

  group("Service Api Response", () {
    test("Fetch Service Api", () async {
      String? token = await Storage.instance.getToken();
      final result = await serviceRepository.fetchService(
        url: '$baseUrl${dotenv.env["FETCH_SERVICE"]}',
        header: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: FormData.fromMap({"page": 1}),
      );

      debugPrint("============Fetch Service Api==============");
      final output = JsonEncoder.withIndent(" ")
          .convert(result.fold((l) => {'error': l.msg}, (r) => r.result));
      debugPrint(output);
    });

    test("Search Service Api", () async {
      String? token = await Storage.instance.getToken();
      final result = await serviceRepository.searchService(
        url: '$baseUrl${dotenv.env["SEARCH_SERVICE"]}',
        body: FormData.fromMap({"search": "Car Wash Services", "page": 1}),
        header: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint("============Search Service Api==============");
      final output = JsonEncoder.withIndent(" ")
          .convert(result.fold((l) => {'error': l.msg}, (r) => r.result));
      debugPrint(output);
    });
  });
}
