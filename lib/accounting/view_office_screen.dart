import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/accounting/screens/account_details_screen.dart';

import '../global controller/languages_controller.dart';
import 'controllers/accounts_of_office_controller.dart';
import 'controllers/transactions_of_office_controller.dart';
import 'screens/transaction_details_screen.dart';

class ViewOfficeScreen extends StatefulWidget {
  final String? officeName;
  final String? officeId;
  final String? location;
  final String? phone;
  final String? address;
  final String? defaultName;
  final String? isactive;
  final String? notes;
  final String? currency;
  final String? openingbalance;
  final String? id;

  const ViewOfficeScreen({
    super.key,
    this.officeId,
    this.officeName,
    this.phone,
    this.address,
    this.currency,
    this.defaultName,
    this.isactive,
    this.location,
    this.notes,
    this.openingbalance,
    this.id,
  });

  @override
  State<ViewOfficeScreen> createState() => _ViewOfficeScreenState();
}

class _ViewOfficeScreenState extends State<ViewOfficeScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final AccountsofOfficeController accountsofOfficeController = Get.put(
    AccountsofOfficeController(),
  );

  final TransactionsOfOfficeController transactionlistController = Get.put(
    TransactionsOfOfficeController(),
  );

  final GetStorage box = GetStorage();

  static const Color primaryColor = Color(0xFF075EAC);
  static const Color backgroundBlue = Color(0xFFC5E3FF);
  static const Color softBlue = Color(0xFFD8EEFF);
  static const Color greenColor = Color(0xFF159A67);
  static const Color redColor = Color(0xFFE74C5E);
  static const Color orangeColor = Color(0xFFFF8A3D);

  @override
  void initState() {
    super.initState();

    accountsofOfficeController.fetchdata(widget.id);
    transactionlistController.fetchdata(widget.id);

    box.write("officeID", widget.id?.toString() ?? "");
  }

  String _text(dynamic value, {String fallback = "--"}) {
    if (value == null) {
      return fallback;
    }

    final String result = value.toString().trim();

    if (result.isEmpty || result.toLowerCase() == "null") {
      return fallback;
    }

    return result;
  }

  String _number(dynamic value, {String fallback = "0"}) {
    if (value == null) {
      return fallback;
    }

    final String rawValue = value.toString().trim();

    if (rawValue.isEmpty || rawValue.toLowerCase() == "null") {
      return fallback;
    }

    final double? amount = double.tryParse(rawValue);

    if (amount == null) {
      return rawValue;
    }

    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }

    return amount.toStringAsFixed(2);
  }

  String _money(dynamic value, dynamic currencyCode) {
    final String amount = _number(value);
    final String code = _text(currencyCode, fallback: "");

    return code.isEmpty ? amount : "$amount $code";
  }

  String _formatTransactionType(dynamic value) {
    final String type = _text(value, fallback: "Transaction");

    return type
        .replaceAll("_", " ")
        .toLowerCase()
        .split(" ")
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              "${word[0].toUpperCase()}${word.substring(1).toLowerCase()}",
        )
        .join(" ");
  }

  String _formatDate(dynamic value) {
    if (value == null) {
      return "--";
    }

    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else {
      date = DateTime.tryParse(value.toString());
    }

    if (date == null) {
      return _text(value);
    }

    final DateTime localDate = date.toLocal();

    const List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    final String day = localDate.day.toString().padLeft(2, "0");
    final String month = months[localDate.month - 1];
    final String year = localDate.year.toString();

    final int hour = localDate.hour == 0
        ? 12
        : localDate.hour > 12
        ? localDate.hour - 12
        : localDate.hour;

    final String minute = localDate.minute.toString().padLeft(2, "0");
    final String period = localDate.hour >= 12 ? "PM" : "AM";

    return "$day $month $year, $hour:$minute $period";
  }

  Color _balanceColor(dynamic value) {
    final double amount = double.tryParse(value?.toString() ?? "0") ?? 0;

    if (amount > 0) {
      return greenColor;
    }

    if (amount < 0) {
      return redColor;
    }

    return Colors.grey.shade700;
  }

  Color _transactionTypeColor(dynamic value) {
    final String type = _text(value, fallback: "").toUpperCase();

    if (type.contains("RECEIVABLE")) {
      return greenColor;
    }

    if (type.contains("PAYABLE")) {
      return redColor;
    }

    if (type.contains("OPENING")) {
      return primaryColor;
    }

    if (type.contains("REVERSAL")) {
      return orangeColor;
    }

    return const Color(0xFF7556D8);
  }

  IconData _transactionTypeIcon(dynamic value) {
    final String type = _text(value, fallback: "").toUpperCase();

    if (type.contains("RECEIVABLE")) {
      return Icons.south_west_rounded;
    }

    if (type.contains("PAYABLE")) {
      return Icons.north_east_rounded;
    }

    if (type.contains("OPENING")) {
      return Icons.account_balance_wallet_outlined;
    }

    if (type.contains("REVERSAL")) {
      return Icons.undo_rounded;
    }

    return Icons.swap_horiz_rounded;
  }

  void _showOfficeDetails(dynamic office) {
    final String officeName = _text(
      office?.name ?? widget.officeName,
      fallback: "Office",
    );

    final String officeCode = _text(office?.code ?? widget.officeId);

    final String phone = _text(office?.phone ?? widget.phone);

    final String location = _text(office?.location ?? widget.location);

    final String address = _text(office?.address ?? widget.address);

    final String notes = _text(office?.notes ?? widget.notes);

    final String accountsCount = _number(office?.accountsCount);

    final String transactionsCount = _number(office?.transactionsCount);

    final bool isActive = office?.isActive ?? false;

    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F4FF),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.business_rounded,
                        color: primaryColor,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            officeName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF1D2733),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            officeCode,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: Colors.grey.shade200),
                const SizedBox(height: 14),
                _dialogInfoRow(
                  icon: Icons.circle,
                  title: "Status",
                  value: isActive ? "Active" : "Inactive",
                  valueColor: isActive ? greenColor : redColor,
                ),
                const SizedBox(height: 12),
                _dialogInfoRow(
                  icon: Icons.phone_outlined,
                  title: languagesController.tr("PHONE"),
                  value: phone,
                ),
                const SizedBox(height: 12),
                _dialogInfoRow(
                  icon: Icons.location_on_outlined,
                  title: "Location",
                  value: location,
                ),
                const SizedBox(height: 12),
                _dialogInfoRow(
                  icon: Icons.home_work_outlined,
                  title: "Address",
                  value: address,
                ),
                const SizedBox(height: 12),
                _dialogInfoRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: "Accounts",
                  value: accountsCount,
                ),
                const SizedBox(height: 12),
                _dialogInfoRow(
                  icon: Icons.receipt_long_outlined,
                  title: "Transactions",
                  value: transactionsCount,
                ),
                if (notes != "--") ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.notes_rounded,
                              size: 17,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              "Notes",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          notes,
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(dynamic transaction) {
    final String currencyCode = _text(
      transaction?.currencyCode ?? transaction?.currency?.code,
      fallback: "",
    );

    final String status = _text(transaction?.status, fallback: "Unknown");

    final bool isPosted = status.toLowerCase() == "posted";

    final Color transactionColor = _transactionTypeColor(
      transaction?.transactionType,
    );

    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 8, 12),
                child: Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: transactionColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        _transactionTypeIcon(transaction?.transactionType),
                        color: transactionColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatTransactionType(
                              transaction?.transactionType,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF1D2733),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _text(
                              transaction?.counterparty?.name,
                              fallback: "Unknown Counterparty",
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: transactionColor.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(
                              "Amount",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _money(transaction?.amount, currencyCode),
                              style: TextStyle(
                                color: _balanceColor(
                                  transaction?.balanceEffect,
                                ),
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 13),
                      _transactionDialogRow(
                        title: "Transaction ID",
                        value: _text(transaction?.id),
                      ),
                      _transactionDialogRow(
                        title: "Status",
                        value: status,
                        valueColor: isPosted ? greenColor : orangeColor,
                      ),
                      _transactionDialogRow(
                        title: "Reference",
                        value: _text(transaction?.reference),
                      ),
                      _transactionDialogRow(
                        title: "Category",
                        value: _formatTransactionType(transaction?.category),
                      ),
                      _transactionDialogRow(
                        title: "Account",
                        value: _text(transaction?.counterpartyAccount?.name),
                      ),
                      _transactionDialogRow(
                        title: "Counterparty",
                        value: _text(transaction?.counterparty?.name),
                      ),
                      _transactionDialogRow(
                        title: "Currency",
                        value: currencyCode.isEmpty ? "--" : currencyCode,
                      ),
                      _transactionDialogRow(
                        title: "Exchange Rate",
                        value: _number(transaction?.exchangeRate),
                      ),
                      _transactionDialogRow(
                        title: "Balance Effect",
                        value: _money(transaction?.balanceEffect, currencyCode),
                        valueColor: _balanceColor(transaction?.balanceEffect),
                      ),
                      _transactionDialogRow(
                        title: "Before Balance",
                        value: _money(transaction?.balanceBefore, currencyCode),
                      ),
                      _transactionDialogRow(
                        title: "After Balance",
                        value: _money(transaction?.balanceAfter, currencyCode),
                      ),
                      _transactionDialogRow(
                        title: "Transaction Date",
                        value: _formatDate(transaction?.transactionDate),
                      ),
                      _transactionDialogRow(
                        title: "Posted At",
                        value: _formatDate(transaction?.postedAt),
                      ),
                      _transactionDialogRow(
                        title: "Created By",
                        value: _text(transaction?.creator?.name),
                      ),
                      _transactionDialogRow(
                        title: "Posted By",
                        value: _text(transaction?.poster?.name),
                      ),
                      if (_text(
                        transaction?.description,
                        fallback: "",
                      ).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Description",
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _text(transaction?.description),
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_text(
                        transaction?.notes,
                        fallback: "",
                      ).isNotEmpty) ...[
                        const SizedBox(height: 9),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Notes",
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _text(transaction?.notes),
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogInfoRow({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: icon == Icons.circle ? 10 : 18,
          color: icon == Icons.circle
              ? valueColor ?? primaryColor
              : primaryColor,
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 95,
          child: Text(
            title,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor ?? Colors.grey.shade800,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _transactionDialogRow({
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? Colors.grey.shade800,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), backgroundBlue],
              ),
            ),
            child: Obx(() {
              if (accountsofOfficeController.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: primaryColor),
                );
              }

              final accountModel =
                  accountsofOfficeController.accountsdetails.value;

              final accountData = accountModel.data;
              final office = accountData?.office;
              final summary = accountData?.summary;

              if (accountData == null) {
                return _buildErrorView();
              }

              return RefreshIndicator(
                color: primaryColor,
                onRefresh: () async {
                  await Future.wait([
                    accountsofOfficeController.fetchdata(widget.id),
                    transactionlistController.fetchdata(widget.id),
                  ]);
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 8, 13, 0),
                  child: Column(
                    children: [
                      _buildBalanceSummaryCard(
                        office,
                        summary?.balanceSummary ?? [],
                      ),
                      const SizedBox(height: 12),
                      _buildTabBar(),
                      const SizedBox(height: 10),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildAccountsTab(office?.accounts ?? []),
                            Obx(() {
                              if (transactionlistController.isLoading.value) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: primaryColor,
                                  ),
                                );
                              }

                              final transactionModel = transactionlistController
                                  .alltransactions
                                  .value;

                              final transactions =
                                  transactionModel.data?.office?.transactions ??
                                  [];

                              return _buildTransactionsTab(transactions);
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.white,
      backgroundColor: Colors.white,
      leading: IconButton(
        onPressed: Get.back,
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: Colors.black87,
        ),
      ),
      titleSpacing: 0,
      title: Text(
        _text(widget.officeName, fallback: "Office Details"),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBalanceSummaryCard(
    dynamic office,
    List<dynamic> balanceSummary,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F4FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  "Balance Summary",
                  style: TextStyle(
                    color: Color(0xFF1D2733),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  _showOfficeDetails(office);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F6FA),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          if (balanceSummary.isEmpty) ...[
            const SizedBox(height: 12),
            Text(
              "No balance summary found",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 9),
            ...balanceSummary.asMap().entries.map((entry) {
              final int index = entry.key;
              final balance = entry.value;

              final String currencyCode = _text(
                balance.currencyCode,
                fallback: "--",
              );

              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            currencyCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _money(balance.netBalance, currencyCode),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _balanceColor(balance.netBalance),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "${_number(balance.accountsCount)} Accounts",
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "R: ${_money(balance.receivableBalance, currencyCode)}",
                            style: const TextStyle(
                              color: greenColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "P: ${_money(balance.payableBalance, currencyCode)}",
                            style: const TextStyle(
                              color: redColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (index != balanceSummary.length - 1) ...[
                    const SizedBox(height: 9),
                    Divider(height: 1, color: Colors.grey.shade200),
                    const SizedBox(height: 9),
                  ],
                ],
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 48,
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: softBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: primaryColor,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFB36B), Color(0xFFE74CD8), Color(0xFF7C5CFF)],
          ),
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE74CD8).withOpacity(0.30),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        tabs: [
          Tab(text: languagesController.tr("ACCOUNTS")),
          Tab(text: languagesController.tr("TRANSACTIONS")),
        ],
      ),
    );
  }

  Widget _buildAccountsTab(List<dynamic> accounts) {
    if (accounts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 35),
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            "No accounts found",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final account = accounts[index];

        final String accountName = _text(
          account.name,
          fallback: "Unnamed Account",
        );

        final String counterpartyName = _text(
          account.counterparty?.name,
          fallback: "Unknown Counterparty",
        );

        final String currencyCode = _text(
          account.currencyCode ?? account.currency?.code,
          fallback: "--",
        );

        final String accountType = _text(account.accountType, fallback: "--");

        return GestureDetector(
          onTap: () {
            print(account.id.toString());
            Get.to(
              () => AccountDetailsScreen(accountID: account.id.toString()),
            );
          },
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      currencyCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        accountName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF1D2733),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        counterpartyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        accountType.toUpperCase(),
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _money(account.currentBalance, currencyCode),
                      style: TextStyle(
                        color: _balanceColor(account.currentBalance),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Opening: ${_money(account.openingBalance, currencyCode)}",
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTransactionsTab(List<dynamic> transactions) {
    if (transactions.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 35),
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            "No transactions found",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];

        final String currencyCode = _text(
          transaction.currencyCode ?? transaction.currency?.code,
          fallback: "--",
        );

        final String status = _text(transaction.status, fallback: "Unknown");

        final bool isPosted = status.toLowerCase() == "posted";

        final Color transactionColor = _transactionTypeColor(
          transaction.transactionType,
        );

        return InkWell(
          onTap: () {
            Get.to(() => TransactionDetailsScreen(transaction: transaction));
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: transactionColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _transactionTypeIcon(transaction.transactionType),
                    color: transactionColor,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.transactionType.toString() == "PAYABLE"
                            ? "I Received"
                            : "I Paid",
                        style: const TextStyle(
                          color: Color(0xFF1D2733),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Text(
                      //   _formatTransactionType(transaction.transactionType),
                      //   maxLines: 1,
                      //   overflow: TextOverflow.ellipsis,
                      //   style: const TextStyle(
                      //     color: Color(0xFF1D2733),
                      //     fontSize: 13,
                      //     fontWeight: FontWeight.w600,
                      //   ),
                      // ),
                      const SizedBox(height: 4),
                      Text(
                        _text(
                          transaction.counterparty?.name,
                          fallback: "Unknown Counterparty",
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(transaction.transactionDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _money(transaction.amount, currencyCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _balanceColor(transaction.balanceEffect),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isPosted
                            ? const Color(0xFFE5F8F0)
                            : const Color(0xFFFFF0E7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: isPosted ? greenColor : orangeColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward,
                  size: 17,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorView() {
    return RefreshIndicator(
      color: primaryColor,
      onRefresh: () async {
        await Future.wait([
          accountsofOfficeController.fetchdata(widget.id),
          transactionlistController.fetchdata(widget.id),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(25),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEAED),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: redColor,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "No office details found",
                  style: TextStyle(
                    color: Color(0xFF1D2733),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    accountsofOfficeController.fetchdata(widget.id);

                    transactionlistController.fetchdata(widget.id);
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text("Try Again"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
