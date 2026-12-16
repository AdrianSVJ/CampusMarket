import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Invalidates remote reads after publication changes, including partial saves.
final productRevisionProvider = NotifierProvider<ProductRevision, int>(
  ProductRevision.new,
);

class ProductRevision extends Notifier<int> {
  @override
  int build() => 0;
  void changed() => state++;
}
