import 'package:get/get.dart';

import '../../../services/api_service.dart';

class WalletController extends GetxController {
  final ApiService _apiService = ApiService.to;

  // Observables for UI state
  final diamondBalance = 0.obs;
  final beanBalance = 0.obs;
  final selectedExchangeIndex = (-1).obs; // -1 means no selection
  final hasAgreedToTerms = false.obs;
  final isLoading = false.obs;

  // Dummy data for exchange options
  final List<Map<String, int>> exchangeOptions = [
    {'beans': 400, 'diamonds': 1000},
    {'beans': 4000, 'diamonds': 10000},
    {'beans': 40000, 'diamonds': 100000},
    {'beans': 80000, 'diamonds': 200000},
  ];

  @override
  void onInit() {
    super.onInit();
    fetchWalletBalance();
  }

  Future<void> fetchWalletBalance() async {
    isLoading.value = true;
    try {
      final response = await _apiService.getMyWallet();
      if (response.statusCode == 200) {
        final data = response.data['wallet'];
        diamondBalance.value = data['diamonds'] ?? 0;
        beanBalance.value = data['coins'] ?? 0; // Assuming 'coins' from API are 'beans' in UI
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch wallet balance.');
      print('Wallet fetch error: $e');
    }
    isLoading.value = false;
  }

  void selectExchange(int index) {
    if (selectedExchangeIndex.value == index) {
      selectedExchangeIndex.value = -1; // Deselect if tapped again
    } else {
      selectedExchangeIndex.value = index;
    }
  }

  void toggleTerms(bool? value) {
    hasAgreedToTerms.value = value ?? false;
  }

  void applyExchange() {
    if (selectedExchangeIndex.value == -1) {
      Get.snackbar('Error', 'Please select an exchange option.');
      return;
    }
    if (!hasAgreedToTerms.value) {
      Get.snackbar('Error', 'You must agree to the terms and conditions.');
      return;
    }

    // TODO: Implement API call for exchange
    Get.snackbar('Success', 'Exchange request sent!');
  }
}
