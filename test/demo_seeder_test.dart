import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ordo_finance/core/storage/demo_seeder.dart';
import 'package:ordo_finance/core/storage/hive_seeder.dart';
import 'package:ordo_finance/data/models/account.dart';
import 'package:ordo_finance/data/models/category.dart';
import 'package:ordo_finance/data/models/transaction.dart';
import 'package:ordo_finance/features/accounts/providers/accounts_provider.dart';

void main() {
  late Directory dir;

  setUpAll(() {
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(AccountTypeAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(CategoryTypeAdapter());
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_demo');
    Hive.init(dir.path);
    await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<Account>('accounts');
    await Hive.openBox<Category>('categories');
    await Hive.openBox<String>('settings');
    await HiveSeeder.seedIfEmpty();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  for (final today in [
    DateTime(2026, 1, 1),
    DateTime(2026, 3, 15),
    DateTime(2026, 12, 31),
  ]) {
    test('datos demo coherentes al $today', () async {
      await DemoSeeder.seedIfEmpty(today: today);
      final accounts = Hive.box<Account>('accounts').values.toList();
      final txs = Hive.box<Transaction>('transactions').values.toList();

      expect(accounts, hasLength(4));
      expect(txs.where((t) => t.date.isAfter(today)), isEmpty);
      expect(
        txs.where(
          (t) => t.type != TransactionType.transfer && t.categoryId == null,
        ),
        isEmpty,
      );
      for (final account in accounts) {
        final balance =
            account.balance +
            computeBalanceDelta(
              transactions: txs,
              accountId: account.id,
              isCredit: account.type == AccountType.credit,
              cutoff: balanceCutoffFor(account),
            );
        expect(balance, greaterThan(0), reason: '${account.name}: $balance');
      }
    });
  }

  test('no toca una base que ya tiene datos', () async {
    await DemoSeeder.seedIfEmpty();
    final before = Hive.box<Transaction>('transactions').length;
    await DemoSeeder.seedIfEmpty();
    expect(Hive.box<Transaction>('transactions').length, before);
  });
}
