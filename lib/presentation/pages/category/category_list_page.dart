import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/pages/category/bloc/category_bloc.dart';
import 'package:finance_app/presentation/pages/category/bloc/category_event.dart';
import 'package:finance_app/presentation/pages/category/bloc/category_state.dart';
import 'package:finance_app/presentation/pages/category/sections/category_list_section.dart';
import 'package:finance_app/presentation/pages/category/widgets/category_form_dialog.dart';
import 'package:finance_app/presentation/widgets/shared/delete_confirm_dialog.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CategoryType _currentType = CategoryType.income;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<CategoryBloc>().add(const LoadCategories());
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        _currentType = _tabController.index == 0
            ? CategoryType.income
            : CategoryType.expense;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog(CategoryType type) {
    showDialog(
      context: context,
      builder: (ctx) => CategoryFormDialog(
        title: 'Tambah Kategori',
        categoryType: type,
        onSave: (name) => _saveCategory(name, type),
      ),
    );
  }

  void _showEditCategoryDialog(CategoryEntity category) {
    showDialog(
      context: context,
      builder: (ctx) => CategoryFormDialog(
        title: 'Edit Kategori',
        categoryType: category.type,
        initialName: category.name,
        onSave: (name) => _updateCategory(category.id, name, category.type),
      ),
    );
  }

  void _saveCategory(String name, CategoryType type) {
    final category = CategoryEntity(id: 0, name: name, type: type);
    context.read<CategoryBloc>().add(AddCategory(category));
  }

  void _updateCategory(int id, String name, CategoryType type) {
    final category = CategoryEntity(id: id, name: name, type: type);
    context.read<CategoryBloc>().add(UpdateCategory(category));
  }

  Future<void> _deleteCategory(CategoryEntity category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => DeleteConfirmDialog(
        title: 'Hapus Kategori',
        message: 'Yakin ingin menghapus "${category.name}"?',
      ),
    );

    if (confirm == true) {
      context.read<CategoryBloc>().add(DeleteCategory(category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryActionSuccess) {
          SnackBarHelper.show(context, message: state.message);
        }
        if (state is CategoryError) {
          SnackBarHelper.show(context, message: state.message, isError: true);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: PrimaryAppBar(
          title: 'Kategori',
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.grey,
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
            ),
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(
                width: 3,
                color: _currentType == CategoryType.income
                    ? AppColors.income
                    : AppColors.expense,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            onTap: (index) {
              setState(() {
                _currentType = index == 0
                    ? CategoryType.income
                    : CategoryType.expense;
              });
            },
            tabs: const [
              Tab(text: 'Pemasukan'),
              Tab(text: 'Pengeluaran'),
            ],
          ),
        ),
        body: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            if (state is CategoryLoading || state is CategoryInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CategoryLoaded) {
              return TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 20,
                      bottom: 100,
                    ),
                    child: CategoryListSection(
                      title: 'Daftar Kategori Pemasukan',
                      categories: state.incomeCategories,
                      icon: Icons.download_rounded,
                      color: AppColors.income,
                      cardColor: cardColor,
                      onEditPressed: _showEditCategoryDialog,
                      onDeletePressed: _deleteCategory,
                    ),
                  ),
                  SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 20,
                      bottom: 100,
                    ),
                    child: CategoryListSection(
                      title: 'Daftar Kategori Pengeluaran',
                      categories: state.expenseCategories,
                      icon: Icons.upload_rounded,
                      color: AppColors.expense,
                      cardColor: cardColor,
                      onEditPressed: _showEditCategoryDialog,
                      onDeletePressed: _deleteCategory,
                    ),
                  ),
                ],
              );
            }

            return const Center(child: Text('Terjadi kesalahan data'));
          },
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
              text: _currentType == CategoryType.income
                  ? 'Tambah Kategori Pemasukan'
                  : 'Tambah Kategori Pengeluaran',
              onPressed: () => _showAddCategoryDialog(_currentType),
            ),
          ),
        ),
      ),
    );
  }
}
