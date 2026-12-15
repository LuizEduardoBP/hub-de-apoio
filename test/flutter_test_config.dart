import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:sqlite3/open.dart';

/// Configuração global da suíte `flutter test`.
///
/// Em distribuições Linux (como Ubuntu/Debian) sem o pacote `libsqlite3-dev`,
/// apenas `libsqlite3.so.0` está instalado. Este hook faz fallback limpo para
/// permitir testes Drift em memória (`NativeDatabase.memory()`) sem setup extra.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (Platform.isLinux) {
    open.overrideFor(OperatingSystem.linux, _openSqliteOnLinux);
  }
  await testMain();
}

DynamicLibrary _openSqliteOnLinux() {
  for (final candidate in const [
    'libsqlite3.so',
    'libsqlite3.so.0',
    '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0',
    '/usr/lib/aarch64-linux-gnu/libsqlite3.so.0',
  ]) {
    try {
      return DynamicLibrary.open(candidate);
    } catch (_) {}
  }
  return DynamicLibrary.open('libsqlite3.so');
}
