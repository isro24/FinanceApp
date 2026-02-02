import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/presentation/pages/debt/form/bloc/debt_form_bloc.dart';
import 'package:finance_app/presentation/pages/debt/form/bloc/debt_form_event.dart';
import 'package:finance_app/presentation/pages/debt/form/bloc/debt_form_state.dart';
import 'package:finance_app/presentation/pages/debt/form/sections/debt_amount_section.dart';
import 'package:finance_app/presentation/pages/debt/form/sections/debt_detail_section.dart';
import 'package:finance_app/presentation/pages/debt/form/sections/debt_general_section.dart';
import 'package:finance_app/presentation/widgets/shared/delete_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:intl/intl.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/type_toggle_button.dart';

class DebtFormPage extends StatefulWidget {
  final int? debtId;
  const DebtFormPage({super.key, this.debtId});

  @override
  State<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends State<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _personController = TextEditingController();
  final _amountController = TextEditingController();

  DebtType _type = DebtType.debt;
  DateTime? _dueDate;
  bool _isPaid = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.debtId == null) {
      _isInitialized = true;
    }
    context.read<DebtFormBloc>().add(InitializeDebtForm(id: widget.debtId));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _personController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final debt = DebtEntity(
      id: widget.debtId,
      title: _titleController.text,
      personName: _personController.text,
      amount: int.parse(_amountController.text.replaceAll('.', '')),
      type: _type,
      dueDate: _dueDate,
      isPaid: _isPaid,
      createdAt: DateTime.now(),
    );

    context.read<DebtFormBloc>().add(SaveDebt(debt));
  }

  Future<void> _showDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteConfirmDialog(
        title: 'Hapus Catatan',
        message: 'Apakah Anda yakin ingin menghapus catatan ini?',
      ),
    );
    if (confirm == true && widget.debtId != null) {
      context.read<DebtFormBloc>().add(DeleteDebt(widget.debtId!));
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _dueDate = date);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkCard : Colors.white;

    final isDebt = _type == DebtType.debt;
    final accentColor = isDebt ? AppColors.expense : AppColors.income;

    return BlocListener<DebtFormBloc, DebtFormState>(
      listener: (context, state) {
        if (state is DebtFormLoaded && !_isInitialized) {
          final debt = state.initialDebt;
          if (debt != null) {
            _titleController.text = debt.title;
            _personController.text = debt.personName;
            _amountController.text = NumberFormat(
              '#,###',
              'id_ID',
            ).format(debt.amount);
            _type = debt.type;
            _dueDate = debt.dueDate;
            _isPaid = debt.isPaid;
          }
          setState(() => _isInitialized = true);
        }
        if (state is DebtFormActionSuccess) {
          SnackBarHelper.showSuccess(context, message: state.message);
          context.pop();
        }
        if (state is DebtFormError) {
          SnackBarHelper.show(context, message: state.message, isError: true);
        }
      },
      child: BlocBuilder<DebtFormBloc, DebtFormState>(
        builder: (context, state) {
          final bool isLoading = state is DebtFormLoading || !_isInitialized;

          return Scaffold(
            backgroundColor: bgColor,
            resizeToAvoidBottomInset: true,
            appBar: PrimaryAppBar(
              title: widget.debtId != null ? 'Edit Catatan' : 'Tambah Catatan',
              actions: [
                if (widget.debtId != null)
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.white,
                    ),
                    onPressed: isLoading ? null : _showDeleteDialog,
                  ),
              ],
            ),
            body: isLoading || state is DebtFormActionSuccess
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                            child: TypeToggleButton(
                              selectedType: _type.value,
                              options: [
                                TypeOption(
                                  label: UiLabels.debt,
                                  value: DebtType.debt.value,
                                  color: AppColors.expense,
                                ),
                                TypeOption(
                                  label: UiLabels.credit,
                                  value: DebtType.credit.value,
                                  color: AppColors.income,
                                ),
                              ],
                              onChanged: (val) => setState(
                                () => _type = DebtType.fromString(val),
                              ),
                            ),
                          ),
                          DebtAmountSection(
                            controller: _amountController,
                            color: accentColor,
                            cardColor: cardColor,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DebtGeneralSection(
                                  titleController: _titleController,
                                  personController: _personController,
                                  cardColor: cardColor,
                                ),
                                const SizedBox(height: 24),
                                DebtDetailSection(
                                  dueDate: _dueDate,
                                  onPickDate: _pickDate,
                                  isPaid: _isPaid,
                                  onPaidChanged: (val) =>
                                      setState(() => _isPaid = val),
                                  showPaidSwitch: widget.debtId != null,
                                  cardColor: cardColor,
                                ),
                                const SizedBox(height: 40),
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
                    color: Colors.black.withAlpha(13),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: PrimaryButton(
                  text: 'Simpan Catatan',
                  onPressed: isLoading ? null : _save,
                  isLoading: isLoading && state is! DebtFormLoaded,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
