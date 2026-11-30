/// A cached value plus whether it is still within its TTL. Repositories use
/// [isFresh] to decide between showing it as-is and refreshing behind it.
class Cached<T> {
  const Cached(this.value, {required this.isFresh});

  final T value;
  final bool isFresh;
}