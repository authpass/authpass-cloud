import 'package:shelf/shelf.dart';

/// Without a [mimeType], the [headers] are for every response.
Middleware customizeHeaders(Map<String, String> headers, {String? mimeType}) {
  final headersAll = headers.map((key, value) => MapEntry(key, [value]));
  return (Handler handler) {
    return (Request request) async {
      final response = await handler(request);
      if (mimeType != null && response.mimeType != mimeType) {
        return response;
      }
      return response.change(headers: {...response.headersAll, ...headersAll});
    };
  };
}
