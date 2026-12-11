import 'dart:io';

/// Falha o build se a cobertura de linhas do lcov ficar abaixo do mínimo.
///
/// Uso: dart run tool/check_coverage.dart [lcov] [minimo]
void main(List<String> args) {
  final path = args.isNotEmpty ? args[0] : 'coverage/lcov.info';
  final minimum = args.length > 1 ? double.parse(args[1]) : 60;

  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Arquivo de cobertura não encontrado: $path');
    exit(2);
  }

  var found = 0;
  var hit = 0;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3).trim());
    } else if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3).trim());
    }
  }

  if (found == 0) {
    stderr.writeln('Nenhum dado de cobertura em $path');
    exit(2);
  }

  final percent = hit / found * 100;
  stdout.writeln(
    'Cobertura de linhas: ${percent.toStringAsFixed(1)}% '
    '($hit/$found) — mínimo ${minimum.toStringAsFixed(0)}%',
  );
  if (percent + 0.001 < minimum) exit(1);
}
