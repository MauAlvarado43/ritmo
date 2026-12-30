import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../domain/video_cut.dart';
import '../api.dart';
import '../api_error.dart';

part 'store_account.dart';
part 'store_actions.dart';
part 'store_base.dart';
part 'store_queries.dart';
part 'store_sync.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();

/// What travels in /me/sync, row by row.
const logKinds = ['workouts', 'sets', 'runs', 'meals', 'water', 'measurements', 'sleep', 'steps'];

/// Everything the app knows, saved on the phone first. The screens read from here and never wait
/// for the network; with a server, what changed is sent when there is a connection.
///
/// - [StoreBase]: the database and its copy in memory.
/// - [StoreQueries]: what the screens ask.
/// - [StoreActions]: what a person changes, apart from their logs.
/// - [StoreSync]: sending and bringing changes.
/// - [StoreAccount]: signing in and out.
class Store extends StoreBase with StoreQueries, StoreActions, StoreSync, StoreAccount {
  Store({super.api, super.path, super.folder});
}

/// The one the whole app uses; tests put theirs.
Store store = Store();
