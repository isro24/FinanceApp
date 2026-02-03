import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/datasources/local/backup_local_datasource.dart';
import 'package:finance_app/data/datasources/local/budget_local_datasource.dart';
import 'package:finance_app/data/datasources/local/category_local_datasource.dart';
import 'package:finance_app/data/datasources/local/debt_local_datasource.dart';
import 'package:finance_app/data/datasources/local/notification_local_datasource.dart';
import 'package:finance_app/data/datasources/local/transaction_local_datasource.dart';
import 'package:finance_app/data/datasources/local/wallet_local_datasource.dart';
import 'package:finance_app/data/datasources/remote/backup_remote_datasource.dart';
import 'package:finance_app/data/datasources/local/auth_local_datasource.dart';
import 'package:finance_app/data/datasources/local/auth_secure_datasource.dart';
import 'package:finance_app/data/repositories/auth_repository_impl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:finance_app/data/repositories/backup_repository_impl.dart';
import 'package:finance_app/data/repositories/budget_repository_impl.dart';
import 'package:finance_app/data/repositories/category_repository_impl.dart';
import 'package:finance_app/data/repositories/debt_repository_impl.dart';
import 'package:finance_app/data/repositories/notification_repository_impl.dart';
import 'package:finance_app/data/repositories/transaction_repository_impl.dart';
import 'package:finance_app/data/repositories/wallet_repository_impl.dart';
import 'package:finance_app/domain/usecases/auth/auth_usecases.dart';
import 'package:finance_app/domain/usecases/auth/get_app_lock_status_usecase.dart';
import 'package:finance_app/domain/usecases/auth/set_app_lock_status_usecase.dart';
import 'package:finance_app/domain/usecases/debt/create_debt_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/update_wallet_balance_usecase.dart';
import 'package:finance_app/domain/usecases/analytic/get_analytic_stats_usecase.dart';
import 'package:finance_app/domain/usecases/backup/get_last_backup_date_usecase.dart';
import 'package:finance_app/domain/usecases/backup/restore_backup_usecase.dart';
import 'package:finance_app/domain/usecases/backup/sign_in_usecase.dart';
import 'package:finance_app/domain/usecases/backup/upload_backup_usecase.dart';
import 'package:finance_app/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:finance_app/domain/usecases/budget/get_budget_detail_usecase.dart';
import 'package:finance_app/domain/usecases/budget/get_budget_list_data_usecase.dart';
import 'package:finance_app/domain/usecases/budget/get_budgets_usecase.dart';
import 'package:finance_app/domain/usecases/budget/set_budget_usecase.dart';
import 'package:finance_app/domain/usecases/category/delete_category_usecase.dart';
import 'package:finance_app/domain/usecases/category/get_categories_usecase.dart';
import 'package:finance_app/domain/usecases/category/get_category_by_id_usecase.dart';
import 'package:finance_app/domain/usecases/category/save_category_usecase.dart';
import 'package:finance_app/domain/usecases/debt/delete_debt_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debt_detail_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debt_transactions_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debts_usecase.dart';
import 'package:finance_app/domain/usecases/debt/pay_debt_usecase.dart';
import 'package:finance_app/domain/usecases/debt/save_debt_usecase.dart';
import 'package:finance_app/domain/usecases/home/get_home_stats_usecase.dart';
import 'package:finance_app/domain/usecases/notification/cancel_all_reminders_usecase.dart';
import 'package:finance_app/domain/usecases/notification/init_notification_usecase.dart';
import 'package:finance_app/domain/usecases/notification/request_notification_permission_usecase.dart';
import 'package:finance_app/domain/usecases/notification/schedule_daily_reminder_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/add_transfer_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/delete_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/get_transaction_form_data_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/get_transactions_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/save_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/get_transaction_stats_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/delete_wallet_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallet_by_id_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallet_detail_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallets_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/save_wallet_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Category
  late final GetCategoriesUseCase getCategoriesUseCase;
  late final GetCategoryByIdUseCase getCategoryByIdUseCase;
  late final SaveCategoryUseCase saveCategoryUseCase;
  late final DeleteCategoryUseCase deleteCategoryUseCase;

  // Wallet
  late final GetWalletsUseCase getWalletsUseCase;
  late final GetWalletDetailUseCase getWalletDetailUseCase;
  late final GetWalletByIdUseCase getWalletByIdUseCase;
  late final SaveWalletUseCase saveWalletUseCase;
  late final DeleteWalletUseCase deleteWalletUseCase;

  // Transaction
  late final GetTransactionsUseCase getTransactionsUseCase;
  late final SaveTransactionUseCase saveTransactionUseCase;
  late final DeleteTransactionUseCase deleteTransactionUseCase;
  late final GetTransactionFormDataUseCase getTransactionFormDataUseCase;
  late final AddTransferUseCase addTransferUseCase;
  late final GetTransactionStatsUseCase getTransactionStatsUseCase;

  // Debt
  late final GetDebtsUseCase getDebtsUseCase;
  late final GetDebtDetailUseCase getDebtDetailUseCase;
  late final SaveDebtUseCase saveDebtUseCase;
  late final DeleteDebtUseCase deleteDebtUseCase;
  late final PayDebtUseCase payDebtUseCase;
  late final GetDebtTransactionsUseCase getDebtTransactionsUseCase;

  // Budget
  late final GetBudgetListDataUseCase getBudgetListDataUseCase;
  late final GetBudgetsUseCase getBudgetsUseCase;
  late final GetBudgetDetailUseCase getBudgetDetailUseCase;
  late final SetBudgetUseCase setBudgetUseCase;
  late final DeleteBudgetUseCase deleteBudgetUseCase;

  // Notification
  late final InitNotificationUseCase initNotificationUseCase;
  late final RequestNotificationPermissionUseCase
  requestNotificationPermissionUseCase;
  late final ScheduleDailyReminderUseCase scheduleDailyReminderUseCase;
  late final CancelAllRemindersUseCase cancelAllRemindersUseCase;

  // Backup
  late final UploadBackupUseCase uploadBackupUseCase;
  late final RestoreBackupUseCase restoreBackupUseCase;
  late final SignInUseCase signInUseCase;
  late final GetLastBackupDateUseCase getLastBackupDateUseCase;

  // Common Stats
  late final GetHomeStatsUseCase getHomeStatsUseCase;
  late final GetAnalyticStatsUseCase getAnalyticStatsUseCase;

  // Auth
  late final SavePinUseCase savePinUseCase;
  late final VerifyPinUseCase verifyPinUseCase;
  late final HasPinUseCase hasPinUseCase;
  late final AuthenticateBiometricUseCase authenticateBiometricUseCase;
  late final IsBiometricAvailableUseCase isBiometricAvailableUseCase;
  late final IsBiometricEnabledUseCase isBiometricEnabledUseCase;
  late final SetBiometricEnabledUseCase setBiometricEnabledUseCase;
  late final GetAppLockStatusUseCase getAppLockStatusUseCase;
  late final SetAppLockStatusUseCase setAppLockStatusUseCase;
  late final GetLockMethodUseCase getLockMethodUseCase;
  late final SetLockMethodUseCase setLockMethodUseCase;

  Future<void> setup() async {
    // Data Sources
    final dbHelper = DatabaseHelper();
    final transactionDataSource = TransactionLocalDataSource(dbHelper);
    final walletDataSource = WalletLocalDataSource(dbHelper);
    final categoryDataSource = CategoryLocalDataSource(dbHelper);
    final debtDataSource = DebtLocalDataSource();
    final budgetDataSource = BudgetLocalDataSource(dbHelper);

    // Repositories
    final prefs = await SharedPreferences.getInstance();
    final authDataSource = AuthLocalDataSourceImpl(LocalAuthentication());
    final authSecureDataSource = AuthSecureDataSourceImpl(
      const FlutterSecureStorage(),
    );
    final authRepo = AuthRepositoryImpl(authDataSource,
      authSecureDataSource,
      prefs,
    );
    final transactionRepo = TransactionRepositoryImpl(transactionDataSource);
    final walletRepo = WalletRepositoryImpl(walletDataSource);
    final categoryRepo = CategoryRepositoryImpl(categoryDataSource);
    final debtRepo = DebtRepositoryImpl(debtDataSource);
    final budgetRepo = BudgetRepositoryImpl(budgetDataSource);

    final notificationRepo = NotificationRepositoryImpl(
      dataSource: NotificationLocalDataSourceImpl(),
    );

    final backupRepo = BackupRepositoryImpl(
      remoteDataSource: BackupRemoteDataSourceImpl(),
      localDataSource: BackupLocalDataSource(),
    );

    // Reusable UseCases
    final updateWalletBalanceUseCase = UpdateWalletBalanceUseCase(walletRepo);

    final createDebtTransactionUseCase = CreateDebtTransactionUseCase(
      transactionRepository: transactionRepo,
      categoryRepository: categoryRepo,
      walletRepository: walletRepo,
    );

    // UseCase Instantiations

    // Category
    getCategoriesUseCase = GetCategoriesUseCase(categoryRepo);
    getCategoryByIdUseCase = GetCategoryByIdUseCase(categoryRepo);
    saveCategoryUseCase = SaveCategoryUseCase(categoryRepo);
    deleteCategoryUseCase = DeleteCategoryUseCase(categoryRepo);

    // Wallet
    getWalletsUseCase = GetWalletsUseCase(walletRepo);
    getWalletDetailUseCase = GetWalletDetailUseCase(
      walletRepo,
      transactionRepo,
      categoryRepo,
    );
    getWalletByIdUseCase = GetWalletByIdUseCase(walletRepo);
    saveWalletUseCase = SaveWalletUseCase(walletRepo);
    deleteWalletUseCase = DeleteWalletUseCase(walletRepo);

    // Transaction
    getTransactionsUseCase = GetTransactionsUseCase(
      transactionRepo,
      categoryRepo,
      walletRepo,
    );
    getDebtTransactionsUseCase = GetDebtTransactionsUseCase(transactionRepo);

    saveTransactionUseCase = SaveTransactionUseCase(
      transactionRepo,
      updateWalletBalanceUseCase,
    );
    deleteTransactionUseCase = DeleteTransactionUseCase(
      transactionRepo,
      updateWalletBalanceUseCase,
    );
    getTransactionFormDataUseCase = GetTransactionFormDataUseCase(
      repository: transactionRepo,
      categoryRepository: categoryRepo,
      walletRepository: walletRepo,
    );
    addTransferUseCase = AddTransferUseCase(
      transactionRepo,
      updateWalletBalanceUseCase,
    );
    getTransactionStatsUseCase = GetTransactionStatsUseCase(transactionRepo);

    // Debt
    getDebtsUseCase = GetDebtsUseCase(debtRepo);
    getDebtDetailUseCase = GetDebtDetailUseCase(debtRepo);
    payDebtUseCase = PayDebtUseCase(
      debtRepo,
      transactionRepo,
      createDebtTransactionUseCase,
    );
    saveDebtUseCase = SaveDebtUseCase(
      debtRepository: debtRepo,
      transactionRepository: transactionRepo,
      categoryRepository: categoryRepo,
      createDebtTransactionUseCase: createDebtTransactionUseCase,
      payDebtUseCase: payDebtUseCase,
    );
    deleteDebtUseCase = DeleteDebtUseCase(debtRepo, transactionRepo);

    // Budget
    getBudgetListDataUseCase = GetBudgetListDataUseCase(
      budgetRepo,
      transactionRepo,
      categoryRepo,
    );
    getBudgetsUseCase = GetBudgetsUseCase(budgetRepo);
    getBudgetDetailUseCase = GetBudgetDetailUseCase(budgetRepo);
    setBudgetUseCase = SetBudgetUseCase(budgetRepo);
    deleteBudgetUseCase = DeleteBudgetUseCase(budgetRepo);

    // Notification
    initNotificationUseCase = InitNotificationUseCase(notificationRepo);
    requestNotificationPermissionUseCase = RequestNotificationPermissionUseCase(
      notificationRepo,
    );
    scheduleDailyReminderUseCase = ScheduleDailyReminderUseCase(
      notificationRepo,
    );
    cancelAllRemindersUseCase = CancelAllRemindersUseCase(notificationRepo);

    // Backup
    uploadBackupUseCase = UploadBackupUseCase(backupRepo);
    restoreBackupUseCase = RestoreBackupUseCase(backupRepo);
    signInUseCase = SignInUseCase(backupRepo);
    getLastBackupDateUseCase = GetLastBackupDateUseCase(backupRepo);

    // Common Stats
    getHomeStatsUseCase = GetHomeStatsUseCase(
      transactionRepository: transactionRepo,
      categoryRepository: categoryRepo,
      walletRepository: walletRepo,
    );

    getAnalyticStatsUseCase = GetAnalyticStatsUseCase(
      transactionRepository: transactionRepo,
      categoryRepository: categoryRepo,
      budgetRepository: budgetRepo,
      walletRepository: walletRepo,
    );

    // Auth
    savePinUseCase = SavePinUseCase(authRepo);
    verifyPinUseCase = VerifyPinUseCase(authRepo);
    hasPinUseCase = HasPinUseCase(authRepo);
    authenticateBiometricUseCase = AuthenticateBiometricUseCase(authRepo);
    isBiometricAvailableUseCase = IsBiometricAvailableUseCase(authRepo);
    isBiometricEnabledUseCase = IsBiometricEnabledUseCase(authRepo);
    setBiometricEnabledUseCase = SetBiometricEnabledUseCase(authRepo);
    getAppLockStatusUseCase = GetAppLockStatusUseCase(authRepo);
    setAppLockStatusUseCase = SetAppLockStatusUseCase(authRepo);
    getLockMethodUseCase = GetLockMethodUseCase(authRepo);
    setLockMethodUseCase = SetLockMethodUseCase(authRepo);
  }
}

final sl = ServiceLocator();
