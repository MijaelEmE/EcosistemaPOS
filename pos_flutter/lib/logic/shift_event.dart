abstract class ShiftEvent {}

class LoadCurrentShift extends ShiftEvent {}

class StartShift extends ShiftEvent {
  final int initialBalanceCents;
  StartShift(this.initialBalanceCents);
}

class EndShift extends ShiftEvent {
  final int finalBalanceCents;
  EndShift(this.finalBalanceCents);
}
