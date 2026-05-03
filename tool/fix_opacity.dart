import 'dart:io';

void main() {
  final dir = Directory('lib');
  for (final file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      var content = file.readAsStringSync();
      if (content.contains('.withOpacity(')) {
        content = content.replaceAllMapped(
          RegExp(r'\.withOpacity\(([^)]+)\)'),
          (match) => '.withValues(alpha: ${match.group(1)})',
        );
        file.writeAsStringSync(content);
        print('Updated ${file.path}');
      }
    }
  }
}
