import 'package:get/get.dart';

import '../models/statistic_model.dart';
import '../services/statistic_service.dart';

// class StatisticController extends GetxController {
//   var isLoading = false.obs;

//   var allstatiscic = StatisticsModel().obs;

//   final RxString selectedCurrencyCode = ''.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     fetchstatistic();
//   }

//   List<CurrencyBalanceData> get currencyList {
//     final list = allstatiscic.value.data?.balanceSummary?.byCurrency ?? [];

//     final Map<String, CurrencyBalanceData> groupedData = {};

//     for (final item in list) {
//       final String currencyCode = item.currencyCode?.trim().toUpperCase() ?? '';

//       if (currencyCode.isEmpty) {
//         continue;
//       }

//       final double receivable =
//           double.tryParse(item.totalReceivable ?? '0') ?? 0;

//       final double payable = double.tryParse(item.totalPayable ?? '0') ?? 0;

//       final double netBalance = double.tryParse(item.netBalance ?? '0') ?? 0;

//       if (groupedData.containsKey(currencyCode)) {
//         final oldData = groupedData[currencyCode]!;

//         groupedData[currencyCode] = CurrencyBalanceData(
//           currencyCode: currencyCode,
//           totalReceivable: oldData.totalReceivable + receivable,
//           totalPayable: oldData.totalPayable + payable,
//           netBalance: oldData.netBalance + netBalance,
//           accountsCount: oldData.accountsCount + (item.accountsCount ?? 0),
//           counterpartiesCount:
//               oldData.counterpartiesCount + (item.counterpartiesCount ?? 0),
//         );
//       } else {
//         groupedData[currencyCode] = CurrencyBalanceData(
//           currencyCode: currencyCode,
//           totalReceivable: receivable,
//           totalPayable: payable,
//           netBalance: netBalance,
//           accountsCount: item.accountsCount ?? 0,
//           counterpartiesCount: item.counterpartiesCount ?? 0,
//         );
//       }
//     }

//     return groupedData.values.toList();
//   }

//   CurrencyBalanceData? get selectedCurrencyData {
//     final currencies = currencyList;

//     if (currencies.isEmpty) {
//       return null;
//     }

//     final selectedCode = selectedCurrencyCode.value;

//     for (final currency in currencies) {
//       if (currency.currencyCode == selectedCode) {
//         return currency;
//       }
//     }

//     return currencies.first;
//   }

//   void selectCurrency(String currencyCode) {
//     selectedCurrencyCode.value = currencyCode;
//   }

//   Future<void> fetchstatistic() async {
//     try {
//       isLoading(true);

//       final value = await StatisticService().fetchstatistic();

//       allstatiscic.value = value;

//       final currencies = currencyList;

//       if (currencies.isNotEmpty) {
//         final selectedExists = currencies.any(
//           (item) => item.currencyCode == selectedCurrencyCode.value,
//         );

//         if (!selectedExists) {
//           selectedCurrencyCode.value = currencies.first.currencyCode;
//         }
//       }
//     } catch (e) {
//       print(e.toString());
//     } finally {
//       isLoading(false);
//     }
//   }
// }

// class CurrencyBalanceData {
//   final String currencyCode;
//   final double totalReceivable;
//   final double totalPayable;
//   final double netBalance;
//   final int accountsCount;
//   final int counterpartiesCount;

//   const CurrencyBalanceData({
//     required this.currencyCode,
//     required this.totalReceivable,
//     required this.totalPayable,
//     required this.netBalance,
//     required this.accountsCount,
//     required this.counterpartiesCount,
//   });
// }

class StatisticController extends GetxController {
  var isLoading = false.obs;

  var allstatiscic = StatisticsModel().obs;

  final RxInt selectedCurrencyIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchstatistic();
  }

  List<BalanceSummaryByCurrency> get currencyList {
    return allstatiscic.value.data?.balanceSummary?.byCurrency ?? [];
  }

  BalanceSummaryByCurrency? get selectedCurrencyData {
    final list = currencyList;

    if (list.isEmpty) {
      return null;
    }

    if (selectedCurrencyIndex.value >= list.length) {
      selectedCurrencyIndex.value = 0;
    }

    return list[selectedCurrencyIndex.value];
  }

  void selectCurrency(int index) {
    selectedCurrencyIndex.value = index;
  }

  Future<void> fetchstatistic() async {
    try {
      isLoading(true);

      final value = await StatisticService().fetchstatistic();

      allstatiscic.value = value;
      selectedCurrencyIndex.value = 0;
    } catch (e) {
      print(e.toString());
    } finally {
      isLoading(false);
    }
  }
}
