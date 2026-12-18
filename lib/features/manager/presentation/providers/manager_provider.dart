import 'package:flutter_riverpod/flutter_riverpod.dart';

class ManagerState {
  final int selectedTab;
  const ManagerState({this.selectedTab = 0});

  ManagerState copyWith({int? selectedTab}) {
    return ManagerState(selectedTab: selectedTab ?? this.selectedTab);
  }
}

class ManagerNotifier extends Notifier<ManagerState> {
  @override
  ManagerState build() => const ManagerState();

  void setTab(int index) {
    if (index < 0 || index > 3) return;
    state = state.copyWith(selectedTab: index);
  }
}

final managerProvider = NotifierProvider<ManagerNotifier, ManagerState>(
  ManagerNotifier.new,
);
