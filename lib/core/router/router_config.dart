import 'package:finance_app/di/service_locator.dart';
import 'package:finance_app/presentation/layouts/main_layout.dart';
import 'package:finance_app/presentation/pages/analytic/analytic_page.dart';
import 'package:finance_app/presentation/pages/analytic/bloc/analytic_event.dart';
import 'package:finance_app/presentation/pages/budget/bloc/budget_event.dart';
import 'package:finance_app/presentation/pages/budget/budget_page.dart';
import 'package:finance_app/presentation/pages/category/category_list_page.dart';
import 'package:finance_app/presentation/pages/debt/detail/debt_detail_page.dart';
import 'package:finance_app/presentation/pages/debt/form/debt_form_page.dart';
import 'package:finance_app/presentation/pages/debt/list/debt_list_page.dart';

import 'package:finance_app/presentation/pages/home/bloc/home_bloc.dart';
import 'package:finance_app/presentation/pages/home/bloc/home_event.dart';
import 'package:finance_app/presentation/pages/home/home_page.dart';
import 'package:finance_app/presentation/pages/onboarding/onboarding_page.dart';
import 'package:finance_app/presentation/pages/setting/setting_page.dart';
import 'package:finance_app/presentation/pages/splash/splash_page.dart';
import 'package:finance_app/presentation/pages/transaction/form/transaction_form_page.dart';
import 'package:finance_app/presentation/pages/transaction/list/bloc/transaction_list_bloc.dart';
import 'package:finance_app/presentation/pages/transaction/form/bloc/transaction_form_bloc.dart';
import 'package:finance_app/presentation/pages/analytic/bloc/analytic_bloc.dart';
import 'package:finance_app/presentation/pages/budget/bloc/budget_bloc.dart';
import 'package:finance_app/presentation/pages/category/bloc/category_bloc.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_bloc.dart';
import 'package:finance_app/presentation/pages/auth/auth_page.dart';
import 'package:finance_app/presentation/pages/auth/bloc/auth_bloc.dart';
import 'package:finance_app/presentation/pages/auth/bloc/auth_event.dart';
import 'package:finance_app/presentation/pages/debt/form/bloc/debt_form_bloc.dart';
import 'package:finance_app/presentation/pages/setting/bloc/setting_bloc.dart';
import 'package:finance_app/presentation/pages/transaction/list/transaction_list_page.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_event.dart';
import 'package:finance_app/presentation/pages/wallet/detail/wallet_detail_page.dart';
import 'package:finance_app/presentation/pages/wallet/form/bloc/wallet_form_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/form/wallet_form_page.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/list/bloc/wallet_list_event.dart';
import 'package:finance_app/presentation/pages/wallet/list/wallet_list_page.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final router = GoRouter(
  initialLocation: RoutePaths.splash,
  routes: [
    GoRoute(
      path: RoutePaths.splash,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SplashPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.4),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 1500),
      ),
    ),
    GoRoute(
      path: RoutePaths.auth,
      builder: (context, state) => BlocProvider(
        create: (context) => AuthBloc(
          verifyPinUseCase: sl.verifyPinUseCase,
          authenticateBiometricUseCase: sl.authenticateBiometricUseCase,
          isBiometricAvailableUseCase: sl.isBiometricAvailableUseCase,
          isBiometricEnabledUseCase: sl.isBiometricEnabledUseCase,
          getAppLockStatusUseCase: sl.getAppLockStatusUseCase,
          getLockMethodUseCase: sl.getLockMethodUseCase,
          hasPinUseCase: sl.hasPinUseCase,
        )..add(AppStarted()),
        child: const AuthPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.onboarding,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const OnboardingPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return MainLayout(child: child);
      },
      routes: [
        GoRoute(
          path: RoutePaths.home,
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: BlocProvider(
              create: (context) =>
                  HomeBloc(getHomeStatsUseCase: sl.getHomeStatsUseCase)
                    ..add(const LoadHomeData()),
              child: const HomePage(),
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0.3, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutQuart,
                            ),
                          ),
                      child: child,
                    ),
                  );
                },
            transitionDuration: const Duration(milliseconds: 1000),
          ),
        ),
        GoRoute(
          path: RoutePaths.transaction,
          builder: (context, state) => BlocProvider(
            create: (context) => TransactionListBloc(
              getTransactionsUseCase: sl.getTransactionsUseCase,
              deleteTransactionUseCase: sl.deleteTransactionUseCase,
            ),
            child: const TransactionListPage(),
          ),
        ),
        GoRoute(
          path: RoutePaths.analytic,
          builder: (context, state) => BlocProvider(
            create: (context) => AnalyticBloc(
              getAnalyticStatsUseCase: sl.getAnalyticStatsUseCase,
            )..add(const LoadAnalyticData()),
            child: const AnalyticPage(),
          ),
        ),
        GoRoute(
          path: RoutePaths.setting,
          builder: (context, state) => BlocProvider(
            create: (context) => SettingBloc(
              requestNotificationPermissionUseCase:
                  sl.requestNotificationPermissionUseCase,
              scheduleDailyReminderUseCase: sl.scheduleDailyReminderUseCase,
              cancelAllRemindersUseCase: sl.cancelAllRemindersUseCase,
              uploadBackupUseCase: sl.uploadBackupUseCase,
              restoreBackupUseCase: sl.restoreBackupUseCase,
              signInUseCase: sl.signInUseCase,
              getLastBackupDateUseCase: sl.getLastBackupDateUseCase,
              setAppLockStatusUseCase: sl.setAppLockStatusUseCase,
              getAppLockStatusUseCase: sl.getAppLockStatusUseCase,
              savePinUseCase: sl.savePinUseCase,
              isPinSetUseCase: sl.hasPinUseCase,
              isBiometricAvailableUseCase: sl.isBiometricAvailableUseCase,
              isBiometricEnabledUseCase: sl.isBiometricEnabledUseCase,
              setBiometricEnabledUseCase: sl.setBiometricEnabledUseCase,
              authenticateBiometricUseCase: sl.authenticateBiometricUseCase,
              getLockMethodUseCase: sl.getLockMethodUseCase,
              setLockMethodUseCase: sl.setLockMethodUseCase,
            ),
            child: const SettingPage(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: RoutePaths.transactionAdd,
      builder: (context, state) {
        final id = state.extra as int?;
        return BlocProvider(
          create: (context) => TransactionFormBloc(
            getFormDataUseCase: sl.getTransactionFormDataUseCase,
            saveTransactionUseCase: sl.saveTransactionUseCase,
            deleteTransactionUseCase: sl.deleteTransactionUseCase,
            addTransferUseCase: sl.addTransferUseCase,
          ),
          child: TransactionFormPage(transactionId: id),
        );
      },
    ),
    GoRoute(
      path: RoutePaths.budget,
      builder: (context, state) => BlocProvider(
        create: (context) => BudgetBloc(
          getBudgetListDataUseCase: sl.getBudgetListDataUseCase,
          setBudgetUseCase: sl.setBudgetUseCase,
          deleteBudgetUseCase: sl.deleteBudgetUseCase,
        )..add(LoadBudgets(DateTime.now())),
        child: const BudgetPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.category,
      builder: (context, state) => BlocProvider(
        create: (context) => CategoryBloc(
          getCategoriesUseCase: sl.getCategoriesUseCase,
          saveCategoryUseCase: sl.saveCategoryUseCase,
          deleteCategoryUseCase: sl.deleteCategoryUseCase,
        ),
        child: const CategoryListPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.debt,
      builder: (context, state) => BlocProvider(
        create: (context) => DebtListBloc(
          getDebtsUseCase: sl.getDebtsUseCase,
          payDebtUseCase: sl.payDebtUseCase,
        ),
        child: const DebtListPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.debtAdd,
      builder: (context, state) {
        final id = state.extra as int?;
        return BlocProvider(
          create: (context) => DebtFormBloc(
            saveDebtUseCase: sl.saveDebtUseCase,
            getDebtDetailUseCase: sl.getDebtDetailUseCase,
            deleteDebtUseCase: sl.deleteDebtUseCase,
          ),
          child: DebtFormPage(debtId: id),
        );
      },
    ),
    GoRoute(
      path: RoutePaths.debtDetail,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final id = extra['id'] as int;
        final title = extra['title'] as String?;
        return DebtDetailPage(debtId: id, initialTitle: title);
      },
    ),
    GoRoute(
      path: RoutePaths.wallet,
      builder: (context, state) => BlocProvider(
        create: (context) => WalletListBloc(
          getWalletsUseCase: sl.getWalletsUseCase,
          deleteWalletUseCase: sl.deleteWalletUseCase,
        )..add(const LoadWallets()),
        child: const WalletListPage(),
      ),
    ),
    GoRoute(
      path: RoutePaths.walletAdd,
      builder: (context, state) {
        final id = state.extra as int?;
        return BlocProvider(
          create: (context) => WalletFormBloc(
            getWalletByIdUseCase: sl.getWalletByIdUseCase,
            saveWalletUseCase: sl.saveWalletUseCase,
            deleteWalletUseCase: sl.deleteWalletUseCase,
          ),
          child: WalletFormPage(walletId: id),
        );
      },
    ),
    GoRoute(
      path: RoutePaths.walletDetail,
      builder: (context, state) {
        final id = state.extra as int;
        return BlocProvider(
          create: (context) => WalletDetailBloc(
            getWalletDetailUseCase: sl.getWalletDetailUseCase,
            deleteWalletUseCase: sl.deleteWalletUseCase,
          )..add(LoadWalletDetail(id)),
          child: WalletDetailPage(walletId: id),
        );
      },
    ),
  ],
);
