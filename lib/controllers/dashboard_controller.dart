import 'package:get/get.dart';
import 'package:watandaronline/services/dashboard_service.dart';

import '../models/dashboard_data_model.dart';

class DashboardController extends GetxController {
  final isLoading = false.obs;

  final alldashboardData = DashboardDataModel().obs;

  Future<void> fetchDashboardData() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final value = await DashboardApi().fetchDashboard();

      alldashboardData.value = value;
    } catch (e) {
      print("Dashboard API Error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
