import 'package:flutter_test/flutter_test.dart';
import 'package:ordo_finance/data/models/transaction.dart';
import 'package:ordo_finance/features/transactions/data/transactions_repository.dart';
import 'package:ordo_finance/features/transactions/providers/transactions_provider.dart';

class _FakeRepository implements TransactionsRepository {
  _FakeRepository(this.items);

  final List<Transaction> items;
  bool failWrites = false;

  void _check() {
    if (failWrites) throw Exception('fallo simulado');
  }

  @override
  Future<List<Transaction>> getAll() async => List.of(items);

  @override
  Future<Transaction> create(Transaction transaction) async {
    _check();
    items.add(transaction);
    return transaction;
  }

  @override
  Future<Transaction> update(Transaction transaction) async {
    _check();
    return transaction;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    items.removeWhere((item) => item.id == id);
  }
}

Transaction _tx(String id, {int amount = 10000}) => Transaction(
  id: id,
  type: TransactionType.expense,
  amount: amount,
  currency: 'MXN',
  accountId: 'a1',
  description: 'Movimiento $id',
  tags: const [],
  date: DateTime(2026, 12, 20),
  createdAt: DateTime(2026, 12, 20),
);

void main() {
  late _FakeRepository repository;
  late TransactionsNotifier notifier;

  setUp(() async {
    repository = _FakeRepository([_tx('t1'), _tx('t2')]);
    notifier = TransactionsNotifier(repository);
    await notifier.refresh();
  });

  test('eliminar devuelve el movimiento y lo quita del estado', () async {
    final deleted = await notifier.deleteTransaction('t1');

    expect(deleted?.id, 't1');
    expect(notifier.state.items.map((t) => t.id), ['t2']);
  });

  test('restaurar tras eliminar lo devuelve (flujo de "Deshacer")', () async {
    final deleted = await notifier.deleteTransaction('t1');
    await notifier.restoreTransaction(deleted!);

    expect(notifier.state.items.map((t) => t.id), containsAll(['t1', 't2']));
    expect(repository.items.map((t) => t.id), contains('t1'));
  });

  test('eliminar un id inexistente devuelve null y no cambia nada', () async {
    expect(await notifier.deleteTransaction('nope'), isNull);
    expect(notifier.state.items, hasLength(2));
  });

  test('si el repositorio falla al eliminar, el estado se revierte', () async {
    repository.failWrites = true;

    expect(await notifier.deleteTransaction('t1'), isNull);
    expect(notifier.state.items, hasLength(2));
    expect(notifier.state.error, isNotNull);
  });

  test('actualizar cambia el monto', () async {
    final original = notifier.state.items.first;
    await notifier.updateTransaction(original.copyWith(amount: 230000));

    expect(
      notifier.state.items.firstWhere((t) => t.id == original.id).amount,
      230000,
    );
  });

  test('addTransactions agrega el lote completo en un solo paso', () async {
    await notifier.addTransactions([_tx('t3'), _tx('t4')]);

    expect(notifier.state.items, hasLength(4));
  });
}
