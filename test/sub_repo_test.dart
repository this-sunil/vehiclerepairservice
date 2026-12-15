import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_repair_service/features/subscription/data/repositories/subscription_repository.dart';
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

  late SubscriptionRepo subscriptionRepo;
  late String baseUrl;

  setUpAll(() async {
    await dotenv.load(fileName: ".env");
    FlutterSecureStorage.setMockInitialValues({
      'key': "35",
      'token': "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpYXQiOjE3ODg1MDY5NDksImV4cCI6MTc4ODUwODc0OX0.NdnrDnHGukAdiiC5GVc8VwAYwIbhLIydy9O32x4R3WA",
    });
    debugPrint("==================================");
    baseUrl = dotenv.env["BASE_URL"].toString();
    debugPrint(baseUrl);
    debugPrint("==================================");
    subscriptionRepo = SubscriptionRepo();
  });

  group("Subscription Plan Api Response", () {
    test("Subscription Plan Api", () async {
      String? token = await Storage.instance.getToken();
      final result = await subscriptionRepo.fetchSubscription(
        url: '$baseUrl${dotenv.env["FETCH_PLAN"]}',
        header: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {},
      );

      debugPrint("============Fetch Service Api==============");
      final output = JsonEncoder.withIndent(" ")
          .convert(result.fold((l) => {'error': l.msg}, (r) => r.result));
      debugPrint(output);
    });
  });
}
