import 'package:flutter/foundation.dart';

class GlobalEventBus {
  static final ValueNotifier<int> onTransactionUpdated = ValueNotifier(0);

  static final ValueNotifier<int> onDebtUpdated = ValueNotifier(0);
  static final ValueNotifier<int> onWalletUpdated = ValueNotifier(0);

  static final ValueNotifier<int> onDataChanged = ValueNotifier(0);

  static void triggerTransactionUpdate() {
    onTransactionUpdated.value++;
    triggerDataChanged();
  }

  static void triggerDebtUpdate() {
    onDebtUpdated.value++;
    triggerDataChanged();
  }

  static void triggerWalletUpdate() {
    onWalletUpdated.value++;
    triggerDataChanged();
  }

  static void triggerDataChanged() {
    onDataChanged.value++;
  }
}
