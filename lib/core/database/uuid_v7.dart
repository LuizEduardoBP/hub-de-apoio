import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Gera um identificador ordenável cronologicamente (UUID v7).
String generateUuidV7() => _uuid.v7();

/// Retorna o timestamp atual em milissegundos UTC.
int nowUtcEpochMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
