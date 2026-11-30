import 'package:flutter/foundation.dart';

/// Ejecuta [action] y devuelve lo que se imprimió con `debugPrint`.
/// Los métodos `record*` del monitor reportan sus alertas por ese canal.
List<String> captureDebugPrint(void Function() action) {
  final logs = <String>[];
  final original = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) logs.add(message);
  };
  try {
    action();
  } finally {
    debugPrint = original;
  }
  return logs;
}

Future<List<String>> captureDebugPrintAsync(
    Future<void> Function() action) async {
  final logs = <String>[];
  final original = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) logs.add(message);
  };
  try {
    await action();
  } finally {
    debugPrint = original;
  }
  return logs;
}
