class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;

  int get pageCount => total == 0 ? 1 : (total + limit - 1) ~/ limit;
}
