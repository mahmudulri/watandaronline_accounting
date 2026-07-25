import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../global controller/languages_controller.dart';
import '../controllers/account_details_controller.dart';
import '../controllers/make_transaction_controller.dart';
import '../controllers/transactions_of_account_controller.dart';

class AccountDetailsScreen extends StatefulWidget {
  const AccountDetailsScreen({super.key, this.accountID});

  final String? accountID;

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final LanguagesController languageController =
      Get.find<LanguagesController>();

  final TransactionsOfAccountController transactionListController = Get.put(
    TransactionsOfAccountController(),
  );

  final AccountDetailsController accountDetailsController = Get.put(
    AccountDetailsController(),
  );

  final MakeTransactionController makeTransactionController = Get.put(
    MakeTransactionController(),
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final accountId = widget.accountID;

    if (accountId == null || accountId.trim().isEmpty) {
      return;
    }

    await Future.wait([
      accountDetailsController.fetchdata(accountId),
      transactionListController.fetchdata(accountId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            languageController.tr("ACCOUNT_DETAILS"),
            style: GoogleFonts.rubik(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          scrolledUnderElevation: 0,
          elevation: 0,
          centerTitle: true,
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFC5E3FF)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Column(
              children: [
                // Auto-size account card
                _buildCompactAccountCard(),

                const SizedBox(height: 14),

                // Fixed transaction header
                _buildTransactionHeader(),

                const SizedBox(height: 10),

                // Only this area scrolls
                Expanded(child: _buildTransactionsSection()),
                Container(
                  height: 50,
                  width: screenWidth,

                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFB36B),
                                Color(0xFFE74CD8),
                                Color(0xFF7C5CFF),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: _buildStatisticAction(
                            icon: Icons.north_east_rounded,
                            title: "I Pay",
                            onTap: () {
                              _showMakeTransactionDialog(
                                initialTransactionType: 'PAYABLE',
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFB36B),
                                Color(0xFFE74CD8),
                                Color(0xFF7C5CFF),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: _buildStatisticAction(
                            icon: Icons.south_west_rounded,
                            title: "I Receive",
                            onTap: () {
                              _showMakeTransactionDialog(
                                initialTransactionType: 'RECEIVABLE',
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMakeTransactionDialog({
    required String initialTransactionType,
  }) async {
    final String? accountId = widget.accountID;

    if (accountId == null || accountId.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Counterparty account ID was not found.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFEDEC),
        colorText: const Color(0xFFD92D20),
        margin: const EdgeInsets.all(12),
      );

      return;
    }

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final TextEditingController amountController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();

    String selectedTransactionType =
        initialTransactionType.toUpperCase() == 'PAYABLE'
        ? 'PAYABLE'
        : 'RECEIVABLE';

    final account = accountDetailsController.alldata.value.data?.account;

    final String currencyCode = account?.currencyCode?.toString() ?? '--';

    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.40),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final bool isPayable = selectedTransactionType == 'PAYABLE';

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 24,
              ),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 480),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: isPayable
                                    ? const Color(0xFFFFF4E5)
                                    : const Color(0xFFE9F9F0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isPayable
                                    ? Icons.north_east_rounded
                                    : Icons.south_west_rounded,
                                color: isPayable
                                    ? const Color(0xFFE08A00)
                                    : const Color(0xFF159455),
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Make Transaction',
                                    style: GoogleFonts.rubik(
                                      color: const Color(0xFF344054),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    account?.name?.toString() ??
                                        'Counterparty account',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.rubik(
                                      color: const Color(0xFF667085),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                if (!makeTransactionController
                                    .isLoading
                                    .value) {
                                  Navigator.pop(dialogContext);
                                }
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFF667085),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        Text(
                          'Transaction Type',
                          style: GoogleFonts.rubik(
                            color: const Color(0xFF344054),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTransactionTypeOption(
                                title: 'I Pay',
                                subtitle: 'Payable',
                                icon: Icons.north_east_rounded,
                                transactionType: 'PAYABLE',
                                selectedTransactionType:
                                    selectedTransactionType,
                                onTap: () {
                                  setDialogState(() {
                                    selectedTransactionType = 'PAYABLE';
                                  });
                                },
                              ),
                            ),

                            const SizedBox(width: 9),

                            Expanded(
                              child: _buildTransactionTypeOption(
                                title: 'I Receive',
                                subtitle: 'Receivable',
                                icon: Icons.south_west_rounded,
                                transactionType: 'RECEIVABLE',
                                selectedTransactionType:
                                    selectedTransactionType,
                                onTap: () {
                                  setDialogState(() {
                                    selectedTransactionType = 'RECEIVABLE';
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        Text(
                          'Amount',
                          style: GoogleFonts.rubik(
                            color: const Color(0xFF344054),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,6}'),
                            ),
                          ],
                          decoration: InputDecoration(
                            hintText: 'Enter amount',
                            prefixIcon: const Icon(
                              Icons.payments_outlined,
                              color: Color(0xFF667085),
                              size: 21,
                            ),
                            suffixText: currencyCode,
                            suffixStyle: GoogleFonts.rubik(
                              color: const Color(0xFF075EAC),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFD),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFF075EAC),
                                width: 1.3,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFFD92D20),
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFFD92D20),
                                width: 1.3,
                              ),
                            ),
                          ),
                          validator: (value) {
                            final String amountText = value?.trim() ?? '';

                            if (amountText.isEmpty) {
                              return 'Please enter amount.';
                            }

                            final double? amount = double.tryParse(amountText);

                            if (amount == null) {
                              return 'Please enter a valid amount.';
                            }

                            if (amount <= 0) {
                              return 'Amount must be greater than zero.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Description',
                          style: GoogleFonts.rubik(
                            color: const Color(0xFF344054),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextFormField(
                          controller: descriptionController,
                          minLines: 3,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: 'Write transaction description',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFD),
                            contentPadding: const EdgeInsets.all(14),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFF075EAC),
                                width: 1.3,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFFD92D20),
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: Color(0xFFD92D20),
                                width: 1.3,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a description.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        Obx(() {
                          final bool isSubmitting =
                              makeTransactionController.isLoading.value;

                          return Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 47,
                                  child: OutlinedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () {
                                            Navigator.pop(dialogContext);
                                          },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF475467),
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: GoogleFonts.rubik(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  height: 47,
                                  child: ElevatedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            final bool isValid =
                                                formKey.currentState
                                                    ?.validate() ??
                                                false;

                                            if (!isValid) {
                                              return;
                                            }

                                            final double amount = double.parse(
                                              amountController.text.trim(),
                                            );

                                            final bool success =
                                                await makeTransactionController
                                                    .makeTransaction(
                                                      counterpartyAccountId:
                                                          widget.accountID,
                                                      transactionType:
                                                          selectedTransactionType,
                                                      amount: amountController
                                                          .text
                                                          .trim(),
                                                      description:
                                                          descriptionController
                                                              .text
                                                              .trim(),
                                                    );

                                            if (!context.mounted) {
                                              return;
                                            }

                                            if (success) {
                                              Navigator.pop(dialogContext);

                                              await _fetchData();
                                            } else {
                                              final String transactionError =
                                                  makeTransactionController
                                                      .errorMessage
                                                      .value
                                                      .trim();

                                              Get.snackbar(
                                                'Transaction Failed',
                                                transactionError.isNotEmpty
                                                    ? transactionError
                                                    : 'Unable to create transaction.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor: const Color(
                                                  0xFFFFEDEC,
                                                ),
                                                colorText: const Color(
                                                  0xFFD92D20,
                                                ),
                                                margin: const EdgeInsets.all(
                                                  12,
                                                ),
                                                duration: const Duration(
                                                  seconds: 4,
                                                ),
                                                isDismissible: true,
                                                shouldIconPulse: false,
                                                icon: const Icon(
                                                  Icons.error_outline_rounded,
                                                  color: Color(0xFFD92D20),
                                                ),
                                              );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: isPayable
                                          ? const Color(0xFFE08A00)
                                          : const Color(0xFF159455),
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                          Colors.grey.shade300,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                    ),
                                    child: isSubmitting
                                        ? const SizedBox(
                                            height: 21,
                                            width: 21,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.3,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                isPayable
                                                    ? Icons.north_east_rounded
                                                    : Icons.south_west_rounded,
                                                size: 19,
                                              ),
                                              const SizedBox(width: 7),
                                              Text(
                                                isPayable
                                                    ? 'Confirm Payment'
                                                    : 'Confirm Receive',
                                                style: GoogleFonts.rubik(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionTypeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String transactionType,
    required String selectedTransactionType,
    required VoidCallback onTap,
  }) {
    final bool isSelected = transactionType == selectedTransactionType;

    final bool isPayable = transactionType == 'PAYABLE';

    final Color mainColor = isPayable
        ? const Color(0xFFE08A00)
        : const Color(0xFF159455);

    final Color backgroundColor = isPayable
        ? const Color(0xFFFFF4E5)
        : const Color(0xFFE9F9F0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? backgroundColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? mainColor : Colors.grey.shade300,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: mainColor, size: 19),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.rubik(
                        color: isSelected ? mainColor : const Color(0xFF344054),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.rubik(
                        color: const Color(0xFF667085),
                        fontSize: 9,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: mainColor, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.08),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.rubik(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactAccountCard() {
    return Obx(() {
      if (accountDetailsController.isLoading.value) {
        return _buildAccountLoadingCard();
      }

      final data = accountDetailsController.alldata.value.data;
      final account = data?.account;
      final statistics = data?.statistics;

      if (account == null) {
        return _buildEmptyCard(
          icon: Icons.account_balance_wallet_outlined,
          title: "Account information not found",
        );
      }

      final currencyCode = account.currencyCode ?? "--";

      final currentBalance = _toDouble(
        account.currentBalance ?? statistics?.currentBalance,
      );

      final receivableAmount = _toDouble(statistics?.receivablesCreated);

      final payableAmount = _toDouble(statistics?.payablesCreated);

      final balanceStatus =
          (account.balanceStatus ?? statistics?.status ?? "receivable")
              .toString()
              .toLowerCase();

      final bool isReceivable = balanceStatus == "receivable";

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4FF),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Color(0xFF075EAC),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.name ?? "Unnamed Account",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.rubik(
                          color: const Color(0xFF344054),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        account.counterparty?.name ?? "--",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.rubik(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: () {
                      _showAccountDetailsDialog(
                        account: account,
                        statistics: statistics,
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 38,
                      width: 38,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFF475467),
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    "$currencyCode ${_formatAmount(currentBalance.abs())}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.rubik(
                      color: const Color(0xFF344054),
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isReceivable
                        ? const Color(0xFFE9F9F0)
                        : const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isReceivable ? "Receivable" : "Payable",
                    style: GoogleFonts.rubik(
                      color: isReceivable
                          ? const Color(0xFF159455)
                          : const Color(0xFFE08A00),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFD),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildBalanceSummary(
                      title: "Receivable",
                      value:
                          "$currencyCode ${_formatAmount(receivableAmount.abs())}",
                      icon: Icons.south_west_rounded,
                      iconColor: const Color(0xFF159455),
                    ),
                  ),
                  Container(height: 44, width: 1, color: Colors.grey.shade300),
                  Expanded(
                    child: _buildBalanceSummary(
                      title: "Payable",
                      value:
                          "$currencyCode ${_formatAmount(payableAmount.abs())}",
                      icon: Icons.north_east_rounded,
                      iconColor: const Color(0xFFE08A00),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBalanceSummary({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.rubik(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.rubik(
                    color: const Color(0xFF344054),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHeader() {
    return Obx(() {
      final transactions =
          transactionListController.alltransactions.value.data?.transactions ??
          [];

      final totalItems =
          transactionListController
              .alltransactions
              .value
              .payload
              ?.pagination
              ?.totalItems ??
          transactions.length;

      return Row(
        children: [
          Expanded(
            child: Text(
              languageController.tr("TRANSACTIONS"),
              style: GoogleFonts.rubik(
                color: const Color(0xFF344054),
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              totalItems.toString(),
              style: GoogleFonts.rubik(
                color: const Color(0xFF075EAC),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTransactionsSection() {
    return Obx(() {
      if (transactionListController.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF075EAC)),
        );
      }

      final transactions =
          transactionListController.alltransactions.value.data?.transactions ??
          [];

      if (transactions.isEmpty) {
        return _buildEmptyCard(
          icon: Icons.receipt_long_outlined,
          title: "No transactions found",
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        physics: const BouncingScrollPhysics(),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];

          return _buildTransactionCard(transaction);
        },
      );
    });
  }

  Widget _buildTransactionCard(dynamic transaction) {
    final transactionType =
        transaction.transactionType?.toString() ?? "TRANSACTION";

    final balanceEffect = _toDouble(transaction.balanceEffect);
    final amount = _toDouble(transaction.amount);

    final bool isPositive = balanceEffect >= 0;
    final currencyCode = transaction.currencyCode?.toString() ?? "--";

    final visual = _getTransactionVisual(transactionType, isPositive);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: visual.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(visual.icon, color: visual.iconColor, size: 22),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _formatText(transactionType),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.rubik(
                          color: const Color(0xFF344054),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${isPositive ? '+' : '-'}$currencyCode "
                      "${_formatAmount(amount.abs())}",
                      style: GoogleFonts.rubik(
                        color: isPositive
                            ? const Color(0xFF159455)
                            : const Color(0xFFD92D20),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  transaction.description?.toString().trim().isNotEmpty == true
                      ? transaction.description.toString()
                      : "No description",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.rubik(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    height: 1.35,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        _formatDate(transaction.transactionDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.rubik(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    _buildStatusBadge(transaction.status?.toString() ?? "--"),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSmallBalanceItem(
                          title: "Before",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(transaction.balanceBefore).abs())}",
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 27,
                        color: Colors.grey.shade300,
                      ),
                      Expanded(
                        child: _buildSmallBalanceItem(
                          title: "After",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(transaction.balanceAfter).abs())}",
                        ),
                      ),
                    ],
                  ),
                ),
                if (transaction.reference != null &&
                    transaction.reference.toString().trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        "Reference: ",
                        style: GoogleFonts.rubik(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          transaction.reference.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.rubik(
                            color: const Color(0xFF667085),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallBalanceItem({
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.rubik(
            color: Colors.grey.shade500,
            fontSize: 10,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: GoogleFonts.rubik(
            color: const Color(0xFF344054),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final normalizedStatus = status.toLowerCase();

    Color backgroundColor;
    Color textColor;

    switch (normalizedStatus) {
      case "posted":
        backgroundColor = const Color(0xFFE9F9F0);
        textColor = const Color(0xFF159455);
        break;

      case "pending":
        backgroundColor = const Color(0xFFFFF4E5);
        textColor = const Color(0xFFE08A00);
        break;

      case "reversed":
      case "cancelled":
      case "failed":
        backgroundColor = const Color(0xFFFFEDEC);
        textColor = const Color(0xFFD92D20);
        break;

      default:
        backgroundColor = const Color(0xFFF2F4F7);
        textColor = const Color(0xFF667085);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _formatText(status),
        style: GoogleFonts.rubik(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showAccountDetailsDialog({
    required dynamic account,
    required dynamic statistics,
  }) {
    final currencyCode = account.currencyCode ?? "--";

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 620),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 12),
                  child: Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4FF),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Color(0xFF075EAC),
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          "Account Details",
                          style: GoogleFonts.rubik(
                            color: const Color(0xFF344054),
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF667085),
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
                        _buildDialogDetailsRow(
                          icon: Icons.person_outline_rounded,
                          label: "Account Name",
                          value: account.name ?? "--",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.people_outline_rounded,
                          label: "Counterparty",
                          value: account.counterparty?.name ?? "--",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.business_outlined,
                          label: "Office",
                          value: account.office?.name ?? "--",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.category_outlined,
                          label: "Account Type",
                          value: _formatText(account.accountType),
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.currency_exchange_rounded,
                          label: "Currency",
                          value: currencyCode,
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.account_balance_wallet_outlined,
                          label: "Opening Balance",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(account.openingBalance).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.payments_outlined,
                          label: "Current Balance",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(account.currentBalance).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.receipt_long_outlined,
                          label: "Total Transactions",
                          value: "${statistics?.totalTransactions ?? 0}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.add_chart_rounded,
                          label: "Positive Effect",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.positiveEffect).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.trending_down_rounded,
                          label: "Negative Effect",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.negativeEffect).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.analytics_outlined,
                          label: "Net Effect",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.netEffect).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.south_west_rounded,
                          label: "Receivables Created",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.receivablesCreated).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.payment_rounded,
                          label: "Receivable Payments",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.receivablePayments).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.north_east_rounded,
                          label: "Payables Created",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.payablesCreated).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.credit_card_rounded,
                          label: "Payable Payments",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.payablePayments).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.tune_rounded,
                          label: "Adjustment Effect",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.adjustmentEffect).abs())}",
                        ),
                        _buildDialogDivider(),
                        _buildDialogDetailsRow(
                          icon: Icons.undo_rounded,
                          label: "Reversal Effect",
                          value:
                              "$currencyCode ${_formatAmount(_toDouble(statistics?.reversalEffect).abs())}",
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFF075EAC),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        "Close",
                        style: GoogleFonts.rubik(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogDetailsRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: const Color(0xFF667085), size: 18),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.rubik(
              color: Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.rubik(
              color: const Color(0xFF344054),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 46, top: 9, bottom: 9),
      child: Divider(height: 1, color: Colors.grey.shade200),
    );
  }

  Widget _buildAccountLoadingCard() {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFF075EAC)),
      ),
    );
  }

  Widget _buildEmptyCard({required IconData icon, required String title}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: const Color(0xFF075EAC), size: 27),
          ),
          const SizedBox(height: 11),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.rubik(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  TransactionVisual _getTransactionVisual(
    String transactionType,
    bool isPositive,
  ) {
    switch (transactionType.toUpperCase()) {
      case "OPENING_BALANCE":
        return const TransactionVisual(
          icon: Icons.account_balance_wallet_outlined,
          iconColor: Color(0xFF075EAC),
          backgroundColor: Color(0xFFEAF4FF),
        );

      case "RECEIVABLE":
        return const TransactionVisual(
          icon: Icons.south_west_rounded,
          iconColor: Color(0xFF159455),
          backgroundColor: Color(0xFFE9F9F0),
        );

      case "RECEIVABLE_PAYMENT":
        return const TransactionVisual(
          icon: Icons.payments_outlined,
          iconColor: Color(0xFF7A5AF8),
          backgroundColor: Color(0xFFF1EEFF),
        );

      case "PAYABLE":
        return const TransactionVisual(
          icon: Icons.north_east_rounded,
          iconColor: Color(0xFFE08A00),
          backgroundColor: Color(0xFFFFF4E5),
        );

      case "PAYABLE_PAYMENT":
        return const TransactionVisual(
          icon: Icons.payment_rounded,
          iconColor: Color(0xFF075EAC),
          backgroundColor: Color(0xFFEAF4FF),
        );

      case "ADJUSTMENT":
        return const TransactionVisual(
          icon: Icons.tune_rounded,
          iconColor: Color(0xFF7A5AF8),
          backgroundColor: Color(0xFFF1EEFF),
        );

      case "REVERSAL":
        return const TransactionVisual(
          icon: Icons.undo_rounded,
          iconColor: Color(0xFFD92D20),
          backgroundColor: Color(0xFFFFEDEC),
        );

      default:
        return TransactionVisual(
          icon: isPositive
              ? Icons.add_card_rounded
              : Icons.credit_card_off_outlined,
          iconColor: isPositive
              ? const Color(0xFF159455)
              : const Color(0xFFD92D20),
          backgroundColor: isPositive
              ? const Color(0xFFE9F9F0)
              : const Color(0xFFFFEDEC),
        );
    }
  }

  double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }

  String _formatAmount(double amount) {
    final bool isWholeNumber = amount == amount.roundToDouble();

    final rawValue = isWholeNumber
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);

    final parts = rawValue.split(".");
    final integerPart = parts.first;

    final formattedInteger = integerPart.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ",",
    );

    if (parts.length == 1) {
      return formattedInteger;
    }

    final decimalPart = parts[1].replaceFirst(RegExp(r'0+$'), '');

    return decimalPart.isEmpty
        ? formattedInteger
        : "$formattedInteger.$decimalPart";
  }

  String _formatText(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return "--";
    }

    return value
        .toString()
        .replaceAll("_", " ")
        .toLowerCase()
        .split(" ")
        .where((word) => word.isNotEmpty)
        .map((word) => "${word[0].toUpperCase()}${word.substring(1)}")
        .join(" ");
  }

  String _formatDate(dynamic date) {
    if (date == null) {
      return "--";
    }

    DateTime? parsedDate;

    if (date is DateTime) {
      parsedDate = date;
    } else {
      parsedDate = DateTime.tryParse(date.toString());
    }

    if (parsedDate == null) {
      return "--";
    }

    final localDate = parsedDate.toLocal();

    final day = localDate.day.toString().padLeft(2, "0");
    final month = localDate.month.toString().padLeft(2, "0");
    final year = localDate.year.toString();

    return "$day/$month/$year";
  }
}

class TransactionVisual {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  const TransactionVisual({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });
}
