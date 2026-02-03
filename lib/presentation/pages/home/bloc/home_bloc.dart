import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/home/get_home_stats_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHomeStatsUseCase _getHomeStatsUseCase;

  HomeBloc({required GetHomeStatsUseCase getHomeStatsUseCase})
    : _getHomeStatsUseCase = getHomeStatsUseCase,
      super(const HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<ToggleBalanceVisibility>(_onToggleBalanceVisibility);

    GlobalEventBus.onTransactionUpdated.addListener(_onGlobalUpdate);
    GlobalEventBus.onDebtUpdated.addListener(_onGlobalUpdate);
    GlobalEventBus.onWalletUpdated.addListener(_onGlobalUpdate);
  }

  void _onGlobalUpdate() {
    add(const LoadHomeData());
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    final currentState = state;
    final prefs = await SharedPreferences.getInstance();
    final isPrivacyModeGlobal = prefs.getBool('privacy_mode') ?? false;

    bool currentShowBalance = !isPrivacyModeGlobal;
    if (currentState is HomeLoaded) {
      currentShowBalance = currentState.showBalance;
    } else {
      emit(const HomeLoading());
    }

    try {
      final stats = await _getHomeStatsUseCase.execute();

      emit(
        HomeLoaded(
          balance: stats.balance,
          income: stats.income,
          expense: stats.expense,
          transactionCount: stats.transactionCount,
          avgExpense: stats.avgExpense,
          maxExpenseTransaction: stats.maxExpenseTransaction,
          maxExpenseCategoryName: stats.maxExpenseCategoryName,
          recentTransactions: stats.recentTransactions,
          categoriesMap: stats.categoriesMap,
          wallets: stats.wallets,
          showBalance: currentShowBalance,
        ),
      );
    } catch (e) {
      emit(HomeError('Gagal memuat data dashboard: $e'));
    }
  }

  void _onToggleBalanceVisibility(
    ToggleBalanceVisibility event,
    Emitter<HomeState> emit,
  ) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      emit(currentState.copyWith(showBalance: !currentState.showBalance));
    }
  }

  @override
  Future<void> close() {
    GlobalEventBus.onTransactionUpdated.removeListener(_onGlobalUpdate);
    GlobalEventBus.onDebtUpdated.removeListener(_onGlobalUpdate);
    GlobalEventBus.onWalletUpdated.removeListener(_onGlobalUpdate);
    return super.close();
  }
}
