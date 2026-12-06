import 'package:material_ui/material_ui.dart';

class SearchBox extends StatefulWidget {
  const SearchBox({
    super.key,
    required this.label,
    required this.query,
    required this.onSearch,
  });

  final String label;
  final String query;
  final ValueChanged<String> onSearch;

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query)
      ..addListener(_refresh);
  }

  @override
  void didUpdateWidget(SearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      labelText: widget.label,
      prefixIcon: const Icon(Icons.search),
      border: const OutlineInputBorder(),
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Искать',
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => widget.onSearch(_controller.text),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Очистить поиск',
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                widget.onSearch('');
              },
            ),
        ],
      ),
    ),
    onSubmitted: widget.onSearch,
  );
}
