import 'package:hive_flutter/hive_flutter.dart';
import 'package:ulid/ulid.dart';

import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';

/// Datos ficticios para la versión de portafolio. Sólo se activa al compilar
/// con `--dart-define=ORDO_DEMO=true`.
abstract final class DemoSeeder {
  static const enabled = bool.fromEnvironment('ORDO_DEMO');

  static const _currency = 'MXN';
  static const _months = 6;

  /// No hace nada si ya hay cuentas o movimientos: nunca mezcla datos
  /// ficticios con los de una persona real.
  static Future<void> seedIfEmpty({DateTime? today}) async {
    final accountsBox = Hive.box<Account>('accounts');
    final transactionsBox = Hive.box<Transaction>('transactions');
    if (accountsBox.isNotEmpty || transactionsBox.isNotEmpty) return;

    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month - (_months - 1));

    Account account(
      String name,
      AccountType type,
      int balance,
      String color, {
      int? cutDay,
    }) => Account(
      id: Ulid().toString(),
      name: name,
      type: type,
      balance: balance,
      currency: _currency,
      color: color,
      isActive: true,
      createdAt: start,
      balanceAsOf: start,
      cutDay: cutDay,
    );

    final checking = account(
      'Nómina',
      AccountType.checking,
      1850000,
      '#2563EB',
    );
    final savings = account('Ahorro', AccountType.savings, 4200000, '#16A34A');
    final cash = account('Efectivo', AccountType.cash, 150000, '#F97316');
    final card = account(
      'Tarjeta Oro',
      AccountType.credit,
      620000,
      '#8B5CF6',
      cutDay: 15,
    );
    await accountsBox.putAll({
      for (final a in [checking, savings, cash, card]) a.id: a,
    });

    final categoriesBox = Hive.box<Category>('categories');
    final categoryIds = {for (final c in categoriesBox.values) c.name: c.id};
    const budgets = {
      'Supermercado': 650000,
      'Restaurantes': 250000,
      'Transporte': 200000,
      'Entretenimiento': 150000,
      'Servicios': 220000,
    };
    for (final c in categoriesBox.values.toList()) {
      final budget = budgets[c.name];
      if (budget != null) {
        await categoriesBox.put(c.id, c.copyWith(budgetLimit: budget));
      }
    }

    final transactions = <Transaction>[];
    for (var i = 0; i < _months; i++) {
      final month = DateTime(start.year, start.month + i);
      final isCurrent = month.year == now.year && month.month == now.month;
      // Variación fija por mes para que la gráfica de tendencia no sea plana.
      final factor = const [92, 108, 97, 115, 89, 100][i];

      void add(
        int day,
        TransactionType type,
        int amount,
        String description,
        Account from, {
        String? category,
        Account? to,
      }) {
        // Horas variadas, y nada queda en el futuro.
        final planned = DateTime(
          month.year,
          month.month,
          day,
          9 + day % 12,
          day * 7 % 60,
        );
        final date = planned.isAfter(now) ? now : planned;
        transactions.add(
          Transaction(
            id: Ulid().toString(),
            type: type,
            amount: amount,
            currency: _currency,
            accountId: from.id,
            toAccountId: to?.id,
            categoryId: category == null ? null : categoryIds[category],
            description: description,
            tags: const [],
            date: date,
            createdAt: date,
          ),
        );
      }

      void spend(
        int day,
        int amount,
        String description,
        Account from,
        String category,
      ) => add(
        day,
        TransactionType.expense,
        amount * factor ~/ 100,
        description,
        from,
        category: category,
      );

      add(
        1,
        TransactionType.income,
        1600000,
        'Quincena',
        checking,
        category: 'Sueldo',
      );
      add(
        15,
        TransactionType.income,
        1600000,
        'Quincena',
        checking,
        category: 'Sueldo',
      );
      if (i.isOdd) {
        add(
          20,
          TransactionType.income,
          450000,
          'Proyecto web',
          checking,
          category: 'Freelance',
        );
      }

      add(
        2,
        TransactionType.transfer,
        1200000,
        'Apartado mensual',
        checking,
        to: savings,
      );
      add(
        3,
        TransactionType.transfer,
        80000,
        'Retiro de cajero',
        checking,
        to: cash,
      );
      add(
        12,
        TransactionType.transfer,
        839700 * factor ~/ 100,
        'Pago de tarjeta',
        checking,
        to: card,
      );

      spend(2, 89900, 'Internet', checking, 'Servicios');
      spend(4, 184500, 'Despensa semanal', card, 'Supermercado');
      spend(5, 21900, 'Streaming', card, 'Entretenimiento');
      spend(6, 68000, 'Gasolina', card, 'Transporte');
      spend(7, 42000, 'Tacos con amigos', cash, 'Restaurantes');
      spend(9, 74300, 'Recibo de luz', checking, 'Servicios');
      spend(11, 162000, 'Despensa semanal', card, 'Supermercado');
      spend(13, 56000, 'Farmacia', checking, 'Salud');
      spend(14, 38500, 'Viajes en app', card, 'Transporte');
      spend(17, 96000, 'Cena de cumpleaños', card, 'Restaurantes');
      spend(18, 143800, 'Despensa semanal', card, 'Supermercado');
      spend(21, 32000, 'Cine', cash, 'Entretenimiento');
      spend(22, 71000, 'Gasolina', card, 'Transporte');
      spend(24, 54000, 'Comida a domicilio', card, 'Restaurantes');
      spend(26, 128000, 'Despensa semanal', checking, 'Supermercado');
    }

    await transactionsBox.putAll({for (final t in transactions) t.id: t});
    await Hive.box<String>('settings').put('currency', _currency);
  }
}
