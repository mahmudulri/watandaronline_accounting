import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';

import '../global controller/languages_controller.dart';
import '../widgets/accountextfield.dart';
import 'controllers/accounting_currency_controller.dart';
import 'controllers/office_list_controller.dart';
import 'controllers/update_party_controller.dart';
import 'models/office_list_model.dart';

class UpdateCounterpartyScreen extends StatefulWidget {
  const UpdateCounterpartyScreen({
    super.key,
    this.partyID,
    this.partyName,
    this.partyType,
    this.phoneNumber,
    this.emailaddress,
    this.currency,
    this.accountingCurrencyId,
    this.officeId,
    this.accountType,
    this.openingBalance,
    this.createDefaultAccount,
  });

  final String? partyID;
  final String? partyName;
  final String? partyType;
  final String? phoneNumber;
  final String? emailaddress;
  final String? currency;

  final int? accountingCurrencyId;
  final int? officeId;

  final String? accountType;
  final dynamic openingBalance;
  final bool? createDefaultAccount;

  @override
  State<UpdateCounterpartyScreen> createState() =>
      _UpdateCounterpartyScreenState();
}

class _UpdateCounterpartyScreenState extends State<UpdateCounterpartyScreen> {
  late final UpdatePartyController updatePartyController;
  late final AccountingCurrencyController currencyController;
  late final OfficeListController officeListController;
  late final LanguagesController languageController;

  final GetStorage box = GetStorage();

  final List<Map<String, String>> accountTypeOptions = [];
  final List<Map<String, String>> typeOptions = [];

  int selectedCurrencyIndex = -1;

  @override
  void initState() {
    super.initState();

    updatePartyController = Get.isRegistered<UpdatePartyController>()
        ? Get.find<UpdatePartyController>()
        : Get.put(UpdatePartyController());

    currencyController = Get.find<AccountingCurrencyController>();

    languageController = Get.find<LanguagesController>();

    officeListController = Get.isRegistered<OfficeListController>()
        ? Get.find<OfficeListController>()
        : Get.put(OfficeListController());

    accountTypeOptions.addAll([
      {'title': languageController.tr('SAVING'), 'value': 'saving'},
      {'title': languageController.tr('CURRENT'), 'value': 'current'},
      {'title': languageController.tr('FIXED'), 'value': 'fixed'},
    ]);

    typeOptions.addAll([
      {'title': languageController.tr('SUPPLIER'), 'value': 'supplier'},
      {'title': languageController.tr('CUSTOMER'), 'value': 'customer'},
      {'title': languageController.tr('DISTRIBUTOR'), 'value': 'distributor'},
    ]);

    updatePartyController.initializeForm(
      name: widget.partyName,
      phone: widget.phoneNumber,
      email: widget.emailaddress,
      type: widget.partyType,
      currencyCode: widget.currency,
      accountingCurrencyId: widget.accountingCurrencyId,
      officeId: widget.officeId,
      accountType: widget.accountType,
      openingBalance: widget.openingBalance,
      shouldCreateDefaultAccount: widget.createDefaultAccount,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    await Future.wait([_loadCurrencyList(), _loadOfficeList()]);

    _restoreCurrencySelection();
  }

  Future<void> _loadCurrencyList() async {
    final currencies =
        currencyController.allcurrencylist.value.data?.currencies ?? [];

    if (currencies.isEmpty && !currencyController.isLoading.value) {
      await currencyController.fetchCurrencyList();
    }
  }

  Future<void> _loadOfficeList() async {
    if (officeListController.isLoading.value) {
      return;
    }

    if (officeListController.finalList.isNotEmpty) {
      return;
    }

    officeListController.initialpage = 1;

    await officeListController.fetchofficelist();
  }

  void _restoreCurrencySelection() {
    final currencies =
        currencyController.allcurrencylist.value.data?.currencies ?? [];

    if (currencies.isEmpty) {
      return;
    }

    int index = -1;

    final int? selectedId =
        updatePartyController.selectedAccountingCurrencyId.value;

    if (selectedId != null) {
      index = currencies.indexWhere((currency) => currency.id == selectedId);
    }

    if (index == -1) {
      final String selectedCode = updatePartyController
          .selectedCurrencyCode
          .value
          .trim()
          .toLowerCase();

      if (selectedCode.isNotEmpty) {
        index = currencies.indexWhere(
          (currency) =>
              currency.code?.toString().trim().toLowerCase() == selectedCode,
        );
      }
    }

    if (index != -1) {
      final currency = currencies[index];

      updatePartyController.selectCurrency(
        id: currency.id,
        code: currency.code?.toString() ?? '',
      );

      if (mounted) {
        setState(() {
          selectedCurrencyIndex = index;
        });
      }
    }
  }

  void showValidationToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      gravity: ToastGravity.CENTER,
    );
  }

  Future<void> validateAndUpdate() async {
    FocusScope.of(context).unfocus();

    final String partyId = widget.partyID?.toString().trim() ?? '';

    final String name = updatePartyController.nameController.text.trim();

    final String phone = updatePartyController.phoneController.text.trim();

    final String email = updatePartyController.emailController.text.trim();

    final String currency = updatePartyController.selectedCurrencyCode.value
        .trim();

    if (partyId.isEmpty || partyId.toLowerCase() == 'null') {
      showValidationToast('Counterparty ID was not found.');
      return;
    }

    if (name.isEmpty) {
      showValidationToast(languageController.tr('NAME_IS_REQUIRED'));
      return;
    }

    if (phone.isEmpty) {
      showValidationToast(languageController.tr('PHONE_NUMBER_IS_REQUIRED'));
      return;
    }

    if (!RegExp(r'^[0-9]{6,15}$').hasMatch(phone)) {
      showValidationToast(languageController.tr('ENTER_A_VALID_PHONE_NUMBER'));
      return;
    }

    if (email.isEmpty) {
      showValidationToast(languageController.tr('EMAIL_IS_REQUIRED'));
      return;
    }

    final RegExp emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      showValidationToast(languageController.tr('ENTER_A_VALID_EMAIL_ADDRESS'));
      return;
    }

    if (currency.isEmpty) {
      showValidationToast(languageController.tr('PLEASE_SELECT_A_CURRENCY'));
      return;
    }

    if (updatePartyController.createDefaultAccount.value &&
        updatePartyController.selectedOfficeId.value == null) {
      showValidationToast(languageController.tr('PLEASE_SELECT_AN_OFFICE'));
      return;
    }

    if (updatePartyController.createDefaultAccount.value &&
        updatePartyController.selectedAccountingCurrencyId.value == null) {
      showValidationToast(languageController.tr('PLEASE_SELECT_A_CURRENCY'));
      return;
    }

    final bool success = await updatePartyController.updateNow(
      partyId: partyId,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          languageController.tr('UPDATE_COUNTER_PARTY'),
          style: GoogleFonts.rubik(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.white,
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              const SizedBox(height: 15),

              Accountextfield(
                controller: updatePartyController.nameController,
                label: languageController.tr('NAME'),
                hint: languageController.tr('COUNTER_PARTY_NAME'),
                height: 55,
              ),

              const SizedBox(height: 15),

              Accountextfield(
                keyboardType: TextInputType.phone,
                controller: updatePartyController.phoneController,
                label: languageController.tr('PHONE_NUMBER'),
                hint: languageController.tr('ENTER_PHONE_NUMBER'),
                height: 55,
              ),

              const SizedBox(height: 15),

              Accountextfield(
                keyboardType: TextInputType.emailAddress,
                controller: updatePartyController.emailController,
                label: languageController.tr('EMAIL'),
                hint: languageController.tr('ENTER_EMAIL_ADDRESS'),
                height: 55,
              ),

              const SizedBox(height: 15),

              Obx(
                () => SizedBox(
                  height: 55,
                  child: DropdownButtonFormField<String>(
                    value: updatePartyController.selectedType.value,
                    isExpanded: true,
                    decoration: dropdownDecoration(
                      languageController.tr('TYPE'),
                    ),
                    items: typeOptions.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['value'],
                        child: Text(
                          item['title'] ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }

                      updatePartyController.selectedType.value = value;
                    },
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Obx(
                () => SizedBox(
                  height: 55,
                  child: DropdownButtonFormField<String>(
                    value: updatePartyController.selectedAccountType.value,
                    isExpanded: true,
                    decoration: dropdownDecoration(
                      languageController.tr('ACCOUNT_TYPE'),
                    ),
                    items: accountTypeOptions.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['value'],
                        child: Text(
                          item['title'] ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value == null) {
                        return;
                      }

                      updatePartyController.selectedAccountType.value = value;
                    },
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: Text(
                        languageController.tr('CREATE_DEFAULT_ACCOUNT'),
                        style: GoogleFonts.rubik(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Switch(
                      value: updatePartyController.createDefaultAccount.value,
                      onChanged: (bool value) {
                        updatePartyController.changeDefaultAccountStatus(value);

                        if (value) {
                          _loadOfficeList();
                        }
                      },
                      activeColor: Colors.green,
                    ),
                  ],
                ),
              ),

              Obx(() {
                if (!updatePartyController.createDefaultAccount.value) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 5, bottom: 15),
                  child: buildOfficeDropdown(),
                );
              }),

              Text(
                languageController.tr('CURRENCY'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                height: 42,
                width: screenWidth,
                child: Obx(() {
                  if (currencyController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }

                  final currencies =
                      currencyController
                          .allcurrencylist
                          .value
                          .data
                          ?.currencies ??
                      [];

                  if (currencies.isEmpty) {
                    return Center(
                      child: Text(languageController.tr('NO_CURRENCY_FOUND')),
                    );
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      final currency = currencies[index];

                      final bool isSelected =
                          selectedCurrencyIndex == index ||
                          updatePartyController
                                  .selectedAccountingCurrencyId
                                  .value ==
                              currency.id;

                      return GestureDetector(
                        onTap: () {
                          final String code =
                              currency.code?.toString().trim() ?? '';

                          updatePartyController.selectCurrency(
                            id: currency.id,
                            code: code,
                          );

                          setState(() {
                            selectedCurrencyIndex = index;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(
                                    0xffD850E7,
                                  ).withValues(alpha: 0.08)
                                : Colors.white,
                            border: Border.all(
                              width: isSelected ? 1.5 : 1,
                              color: isSelected
                                  ? const Color(0xffD850E7)
                                  : Colors.grey.shade300,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            currency.code?.toString() ?? '',
                            style: TextStyle(
                              color: isSelected
                                  ? const Color(0xffD850E7)
                                  : Colors.grey.shade700,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              const SizedBox(height: 20),

              Accountextfield(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                controller: updatePartyController.balanceController,
                label: languageController.tr('OPENING_BALANCE'),
                hint: languageController.tr('ENTER_OPENING_BALANCE'),
                height: 55,
              ),

              const SizedBox(height: 20),

              Obx(
                () => GestureDetector(
                  onTap: updatePartyController.isLoading.value
                      ? null
                      : validateAndUpdate,
                  child: Opacity(
                    opacity: updatePartyController.isLoading.value ? 0.65 : 1,
                    child: Container(
                      height: 55,
                      width: screenWidth,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/svg/abutton.webp'),
                          fit: BoxFit.fill,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: updatePartyController.isLoading.value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              languageController.tr('UPDATE_NOW'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildOfficeDropdown() {
    return Obx(() {
      if (officeListController.isLoading.value &&
          officeListController.finalList.isEmpty) {
        return Container(
          height: 55,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 23,
            height: 23,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      }

      final List<Office> offices = officeListController.finalList
          .where((office) => office.id != null)
          .toList();

      if (offices.isEmpty) {
        return Container(
          height: 55,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(child: Text(languageController.tr('NO_OFFICE_FOUND'))),
              IconButton(
                onPressed: () {
                  officeListController.initialpage = 1;
                  officeListController.finalList.clear();

                  officeListController.fetchofficelist();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        );
      }

      final int? selectedOfficeId =
          updatePartyController.selectedOfficeId.value;

      final bool selectedOfficeExists = offices.any(
        (office) => office.id == selectedOfficeId,
      );

      return DropdownButtonFormField<int>(
        value: selectedOfficeExists ? selectedOfficeId : null,
        isExpanded: true,
        decoration: dropdownDecoration(languageController.tr('SELECT_OFFICE')),
        hint: Text(
          languageController.tr('PLEASE_SELECT_AN_OFFICE'),
          overflow: TextOverflow.ellipsis,
        ),
        items: offices.map((Office office) {
          final String name = office.name?.trim().isNotEmpty == true
              ? office.name!.trim()
              : 'Office #${office.id}';

          final String code = office.code?.trim() ?? '';

          return DropdownMenuItem<int>(
            value: office.id,
            child: Text(
              code.isEmpty ? name : '$name ($code)',
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (int? officeId) {
          updatePartyController.selectOffice(officeId);
        },
      );
    });
  }

  InputDecoration dropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xffD850E7), width: 1.5),
      ),
      contentPadding: EdgeInsets.symmetric(
        vertical: box.read('direction') == 'rtl' ? 12 : 15,
        horizontal: 12,
      ),
    );
  }
}
