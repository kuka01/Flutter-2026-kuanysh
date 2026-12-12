import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class ItemRepository {
  Future<List<String>> fetch();
}

class FakeItemRepository implements ItemRepository {
  bool fail = true; // first call fails → shows the error branch
  bool empty = false;

  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (fail) {
      fail = false; // Retry will succeed
      throw Exception('No connection');
    }
    return empty ? const [] : const ['Apple', 'Banana', 'Cherry'];
  }
}

sealed class ListState {
  const ListState();
}

class Loading extends ListState {
  const Loading();
}

class Failed extends ListState {
  const Failed(this.message);
  final String message;
}

class Loaded extends ListState {
  const Loaded(this.items);
  final List<String> items;
}

/// No BuildContext, no `mounted`: a model does not know about widgets.
class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemRepository _repo;
  ListState state = const Loading();

  Future<void> load() async {
    state = const Loading();
    notifyListeners();
    try {
      state = Loaded(await _repo.fetch());
    } on Exception catch (e) {
      state = Failed('$e');
    }
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ItemsModel(FakeItemRepository())..load(),
      child: const MaterialApp(home: ItemsScreen()),
    ),
  );
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ItemsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: switch (m.state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              FilledButton(onPressed: m.load, child: const Text('Retry')),
            ],
          ),
        ),
        Loaded(:final items) when items.isEmpty => const Center(
          child: Text('Nothing here yet'),
        ),
        Loaded(:final items) => ListView(
          children: [for (final i in items) ListTile(title: Text(i))],
        ),
      },
    );
  }
}
