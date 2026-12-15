import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_repair_service/features/shop/data/repositories/search_shop_repository.dart';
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

  late SearchShopRepo searchShopRepo;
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
    searchShopRepo = SearchShopRepo();
  });

  group("Search city Api Response", () {
    test("Search City Api", () async {
      String? token = await Storage.instance.getToken();
      final result = await searchShopRepo.searchByCity(
        url: '$baseUrl${dotenv.env["SEARCH_BY_CITY"]}',
        header: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {"page": 1, "city": "Pune"},
      );

      debugPrint("============Fetch Service Api==============");
      final output = JsonEncoder.withIndent(" ")
          .convert(result.fold((l) => {'error': l.msg}, (r) => r.result));
      debugPrint(output);
    });
  });
}
