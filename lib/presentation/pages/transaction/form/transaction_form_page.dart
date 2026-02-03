import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/pages/transaction/form/bloc/transaction_form_bloc.dart';
import 'package:finance_app/presentation/pages/transaction/form/bloc/transaction_form_event.dart';
import 'package:finance_app/presentation/pages/transaction/form/bloc/transaction_form_state.dart';
import 'package:finance_app/presentation/pages/transaction/form/sections/transaction_detail_section.dart';
import 'package:finance_app/presentation/pages/transaction/form/sections/transaction_main_section.dart';
import 'package:finance_app/presentation/pages/transaction/form/sections/transaction_note_section.dart';

import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:finance_app/presentation/widgets/shared/type_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

class TransactionFormPage extends StatefulWidget {
  final int? transactionId;
  const TransactionFormPage({super.key, this.transactionId});

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  DateTime _selectedDate = DateTime.now();
  int? _categoryId;
  int? _walletId;
  int? _targetWalletId;
  bool _isSystemTransaction = false;

  @override
  void initState() {
    super.initState();
    context.read<TransactionFormBloc>().add(
      InitializeTransactionForm(id: widget.transactionId),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_type == TransactionType.transfer) {
      if (_walletId == null || _targetWalletId == null) {
        SnackBarHelper.showError(
          context,
          message: 'Pilih dompet sumber dan tujuan',
        );
        return;
      }
      if (_walletId == _targetWalletId) {
        SnackBarHelper.showError(
          context,
          message: 'Dompet tujuan tidak boleh sama dengan sumber',
        );
        return;
      }
      final amount = int.parse(_amountController.text.replaceAll('.', ''));
      context.read<TransactionFormBloc>().add(
        SaveTransferTransaction(
          amount: amount,
          note: _noteController.text,
          date: _selectedDate,
          sourceWalletId: _walletId!,
          targetWalletId: _targetWalletId!,
        ),
      );
      return;
    }

    if (_categoryId == null) {
      SnackBarHelper.showError(
        context,
        message: 'Pilih kategori terlebih dahulu',
      );
      return;
    }

    final transaction = TransactionEntity(
      id: widget.transactionId ?? 0,
      amount: int.parse(_amountController.text.replaceAll('.', '')),
      type: _type,
      categoryId: _categoryId!,
      note: _noteController.text,
      date: _selectedDate,
      walletId: _walletId ?? 1,
    );

    context.read<TransactionFormBloc>().add(SaveTransaction(transaction));
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : Colors.white;

    return BlocListener<TransactionFormBloc, TransactionFormState>(
      listener: (context, state) {
        if (state is TransactionFormLoaded) {
          final tx = state.initialTransaction;
          if (tx != null) {
            final fmf = NumberFormat('#,###', 'id_ID');
            _amountController.text = fmf.format(tx.amount);
            _noteController.text = tx.note ?? '';
            _type = tx.type;
            _selectedDate = tx.date;
            _categoryId = tx.categoryId;
            _walletId = tx.walletId;
            _targetWalletId = state.counterpartWalletId;
            _isSystemTransaction = state.isSystemTransaction;
          } else if (_walletId == null && state.wallets.isNotEmpty) {
            _walletId = state.wallets.first.id;
          }
          setState(() {});
        }
        if (state is TransactionFormActionSuccess) {
          SnackBarHelper.showSuccess(context, message: state.message);
          context.pop(true);
        }
        if (state is TransactionFormError) {
          SnackBarHelper.show(context, message: state.message, isError: true);
        }
      },
      child: BlocBuilder<TransactionFormBloc, TransactionFormState>(
        buildWhen: (previous, current) =>
            current is! TransactionFormActionSuccess,
        builder: (context, state) {
          final isLoading = state is TransactionFormLoading;
          final categories = (state is TransactionFormLoaded)
              ? state.categories
              : <CategoryEntity>[];
          final selectedCategory = categories
              .where((c) => c.id == _categoryId)
              .firstOrNull;

          return Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: PrimaryAppBar(
              title: widget.transactionId != null
                  ? 'Edit Transaksi'
                  : 'Tambah Transaksi',
              actions: [],
            ),
            body: isLoading && state is! TransactionFormLoaded
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                            child: Column(
                              children: [
                                TypeToggleButton(
                                  enabled: widget.transactionId == null,
                                  selectedType: _type.value,
                                  options: [
                                    TypeOption(
                                      label: UiLabels.expense,
                                      value: TransactionType.expense.value,
                                      color: AppColors.expense,
                                    ),
                                    TypeOption(
                                      label: UiLabels.income,
                                      value: TransactionType.income.value,
                                      color: AppColors.income,
                                    ),
                                    TypeOption(
                                      label: UiLabels.transfer,
                                      value: TransactionType.transfer.value,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                  onChanged: (val) => setState(() {
                                    _type = TransactionType.fromString(val);
                                    _categoryId = null;
                                  }),
                                ),
                                const SizedBox(height: 20),
                                TransactionMainSection(
                                  selectedType: _type,
                                  onTypeChanged: (val) => setState(() {
                                    _type = val;
                                    _categoryId = null;
                                  }),
                                  amountController: _amountController,
                                  cardColor: cardColor,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TransactionDetailSection(
                                  categories: categories,
                                  wallets: state is TransactionFormLoaded
                                      ? state.wallets
                                      : [],
                                  selectedCategory: selectedCategory,
                                  selectedWalletId: _walletId,
                                  onCategoryChanged: (val) =>
                                      setState(() => _categoryId = val?.id),
                                  onWalletChanged: (val) =>
                                      setState(() => _walletId = val?.id),
                                  onRefreshCategories: () {
                                    context.read<TransactionFormBloc>().add(
                                      const LoadFormCategories(),
                                    );
                                  },
                                  transactionType: _type.value,
                                  selectedDate: _selectedDate,
                                  onDateTap: _pickDate,
                                  cardColor: cardColor,
                                  targetWalletId: _targetWalletId,
                                  onTargetWalletChanged: (val) =>
                                      setState(() => _targetWalletId = val?.id),
                                  disableCategory:
                                      _isSystemTransaction || _categoryId == 0,
                                ),
                                const SizedBox(height: 16),
                                TransactionNoteSection(
                                  noteController: _noteController,
                                  cardColor: cardColor,
                                ),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withAlpha(13),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: PrimaryButton(
                  text: 'Simpan Transaksi',
                  onPressed: isLoading ? null : _save,
                  isLoading: isLoading,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
