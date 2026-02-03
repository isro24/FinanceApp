import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:intl/intl.dart';
import 'package:finance_app/presentation/pages/wallet/form/bloc/wallet_form_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/form/bloc/wallet_form_event.dart';
import 'package:finance_app/presentation/pages/wallet/form/bloc/wallet_form_state.dart';
import 'package:finance_app/presentation/pages/wallet/form/sections/wallet_color_section.dart';
import 'package:finance_app/presentation/pages/wallet/form/sections/wallet_icon_section.dart';
import 'package:finance_app/presentation/pages/wallet/form/sections/wallet_name_section.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class WalletFormPage extends StatefulWidget {
  final int? walletId;
  const WalletFormPage({super.key, this.walletId});

  @override
  State<WalletFormPage> createState() => _WalletFormPageState();
}

class _WalletFormPageState extends State<WalletFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  String? _selectedIcon;
  Color? _selectedColor;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    context.read<WalletFormBloc>().add(
      InitializeWalletForm(id: widget.walletId),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final wallet = WalletEntity(
      id: widget.walletId ?? 0,
      name: _nameController.text,
      balance: parseCurrencyString(_balanceController.text) ?? 0,
      icon:
          _selectedIcon ??
          Icons.account_balance_wallet_rounded.codePoint.toString(),
      color: _selectedColor?.value.toString(),
      createdAt: DateTime.now(),
    );

    context.read<WalletFormBloc>().add(SaveWallet(wallet));
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedIcon = image.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletFormBloc, WalletFormState>(
      listener: (context, state) {
        if (state is WalletFormLoaded) {
          final wallet = state.initialWallet;
          if (wallet != null) {
            _nameController.text = wallet.name;
            _balanceController.text = NumberFormat(
              '#,###',
              'id_ID',
            ).format(wallet.balance);
            _selectedIcon = wallet.icon;
            if (wallet.color != null) {
              _selectedColor = Color(int.parse(wallet.color!));
            }
          }
        }
        if (state is WalletFormActionSuccess) {
          SnackBarHelper.showSuccess(context, message: state.message);
          context.pop();
        }
        if (state is WalletFormError) {
          SnackBarHelper.showError(context, message: state.message);
        }
      },
      child: Scaffold(
        appBar: PrimaryAppBar(
          title: widget.walletId != null ? 'Edit Dompet' : 'Tambah Dompet',
        ),
        body: BlocBuilder<WalletFormBloc, WalletFormState>(
          builder: (context, state) {
            if (state is WalletFormLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WalletNameSection(
                      nameController: _nameController,
                      balanceController: _balanceController,
                    ),
                    const SizedBox(height: 20),
                    WalletColorSection(
                      selectedColor: _selectedColor,
                      onColorSelected: (color) {
                        setState(() => _selectedColor = color);
                      },
                    ),
                    const SizedBox(height: 20),
                    WalletIconSection(
                      selectedIcon: _selectedIcon,
                      onIconSelected: (iconCode) {
                        setState(() => _selectedIcon = iconCode);
                      },
                      onBrandSelected: (brand) {
                        setState(() {
                          if (brand.imageAsset != null) {
                            _selectedIcon = brand.imageAsset;
                          } else {
                            _selectedIcon = brand.defaultIcon.codePoint
                                .toString();
                          }
                          _selectedColor = brand.color;
                        });
                      },
                      onPickImage: _pickImage,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkCard
                : AppColors.white,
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
            child: PrimaryButton(text: 'Simpan Dompet', onPressed: _save),
          ),
        ),
      ),
    );
  }
}
