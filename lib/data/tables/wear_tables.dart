import 'package:drift/drift.dart';

/// Durable receipt and conflict inbox. Transport acknowledgements follow commit.
class WearReceipts extends Table {
  TextColumn get id => text()();
  IntColumn get revision => integer()();
  TextColumn get payloadJson => text()();
  TextColumn get sha256 => text()();
  TextColumn get state => text()();
  TextColumn get kind => text()();
  @override
  Set<Column> get primaryKey => {id};
}
