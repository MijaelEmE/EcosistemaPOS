import '../data/local/db.dart';

enum ShiftStatus { initial, loading, open, closed, error }

class ShiftState {
  final ShiftStatus status;
  final Shift? currentShift;
  final String? errorMessage;

  ShiftState({
    this.status = ShiftStatus.initial,
    this.currentShift,
    this.errorMessage,
  });

  bool get isOpen => status == ShiftStatus.open;

  ShiftState copyWith({
    ShiftStatus? status,
    Shift? currentShift,
    String? errorMessage,
  }) {
    return ShiftState(
      status: status ?? this.status,
      currentShift: currentShift ?? this.currentShift,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
