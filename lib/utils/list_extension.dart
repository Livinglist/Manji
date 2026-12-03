import 'dart:math';

extension ListExtension<E> on List<E> {
  bool containsWhere(bool Function(E) test) => any(test);

  List<E> getThenRemoveWhere(bool Function(E) test) {
    final List<E> matches = where(test).toList();
    removeWhere(test);
    return matches;
  }

  List<E> takeRandomly(int amount) {
    RangeError.checkValueInInterval(amount, 0, length, 'amount');
    final List<E> shuffled = List<E>.of(this)..shuffle(Random());
    return shuffled.take(amount).toList();
  }
}
