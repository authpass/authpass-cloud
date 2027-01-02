import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../server_utils.dart';

const _api = '../authpass_cloud_shared/lib/src/api/authpass_cloud.openapi.yaml';

/// The headers which the app sends, by the path which needs them. Those with
/// `x-` are only for other servers.
Iterable<(String path, String header)> _headersOfApp() sync* {
  final api = loadYaml(File(_api).readAsStringSync()) as YamlMap;
  for (final MapEntry(key: path as String, value: methods as YamlMap)
      in (api['paths'] as YamlMap).entries) {
    for (final method in methods.values.whereType<YamlMap>()) {
      final parameters = method['parameters'] as YamlList? ?? YamlList();
      for (final parameter in parameters.cast<YamlMap>()) {
        final name = parameter['name'] as String;
        if (parameter['in'] == 'header' && !name.startsWith('x-')) {
          yield (path, name.toLowerCase());
        }
      }
    }
  }
}

void main() {
  serverTest('a browser lets the web app send each header', (server) async {
    final headers = _headersOfApp().toSet();
    expect(headers, contains(('/filecloud/file', 'filename')));
    for (final (path, header) in headers) {
      final response = await server.preflight(
        path,
        origin: 'https://web.authpass.app',
      );
      expect(response.status, 200);
      expect(
        response.headers['access-control-allow-headers']?.split(','),
        contains(header),
        reason: path,
      );
    }
  });

  serverTest('no other website may send requests', (server) async {
    final response = await server.preflight(
      '/filecloud/file',
      origin: 'https://example.com',
    );
    expect(response.headers, isNot(contains('access-control-allow-origin')));
  });
}
