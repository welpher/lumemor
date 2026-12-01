import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selection is the set of selected ids: non-empty means selecting, so
/// clearing the last tile leaves the mode by construction (§7.4). There is
/// no separate boolean to get out of sync.
class SelectionController extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  bool get isSelecting => state.isNotEmpty;

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
  }

  /// Selection entry from a long press: the pressed tile joins the set.
  void include(String id) {
    if (state.contains(id)) return;
    state = {...state, id};
  }

  void selectAll(Iterable<String> ids) {
    state = {...ids};
  }

  void clear() {
    state = const {};
  }
}

final selectionProvider = NotifierProvider<SelectionController, Set<String>>(
  SelectionController.new,
);
