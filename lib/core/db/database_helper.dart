import 'dart:async';
import 'package:finance_app/core/constants/debt_constants.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'finance.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Implementasi upgrade database
  }

  Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    // Tabel Kategori
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        is_system INTEGER DEFAULT 0
      )
    ''');

    // Tabel Dompet
    await db.execute('''
      CREATE TABLE wallets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance INTEGER NOT NULL DEFAULT 0,
        icon TEXT,
        color TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP      
      )
    ''');

    // Tabel Anggaran
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (category_id) REFERENCES categories (id)
          ON DELETE CASCADE
          ON UPDATE CASCADE,
        UNIQUE(category_id, month, year)
      )
    ''');

    // Tabel Hutang
    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        person_name TEXT NOT NULL,
        amount INTEGER NOT NULL,
        due_date DATETIME,
        type TEXT NOT NULL CHECK (type IN ('debt', 'credit')),
        is_paid INTEGER DEFAULT 0,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabel Transaksi
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        category_id INTEGER NOT NULL,
        wallet_id INTEGER NOT NULL,
        debt_id INTEGER,
        date DATETIME NOT NULL,
        note TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (category_id) REFERENCES categories (id)
          ON DELETE CASCADE
          ON UPDATE CASCADE,
        FOREIGN KEY (wallet_id) REFERENCES wallets (id)
          ON DELETE CASCADE
          ON UPDATE CASCADE,
        FOREIGN KEY (debt_id) REFERENCES debts (id)
          ON DELETE CASCADE
          ON UPDATE CASCADE
      )
    ''');

    // Menambahkan data awal
    await db.insert('wallets', {
      'name': DebtConstants.defaultWalletName,
      'balance': 0,
      'icon': '0xe850',
    });

    // Menambahkan data awal kategori hutang (Ditandai sebagai sistem)
    final defaultCategories = [
      {
        'name': DebtConstants.categoryReceiveDebt,
        'type': 'income',
        'is_system': 1,
      },
      {
        'name': DebtConstants.categoryPayDebt,
        'type': 'expense',
        'is_system': 1,
      },
      {
        'name': DebtConstants.categoryGiveCredit,
        'type': 'expense',
        'is_system': 1,
      },
      {
        'name': DebtConstants.categoryReceiveCredit,
        'type': 'income',
        'is_system': 1,
      },
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }
}
