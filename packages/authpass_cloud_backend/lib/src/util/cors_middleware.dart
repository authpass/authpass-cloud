import 'package:shelf/shelf.dart';

const accessControlAllowOrigin = 'Access-Control-Allow-Origin';
const accessControlExposeHeaders = 'Access-Control-Expose-Headers';
const accessControlAllowCredentials = 'Access-Control-Allow-Credentials';
const accessControlAllowHeaders = 'Access-Control-Allow-Headers';
const accessControlAllowMethods = 'Access-Control-Allow-Methods';
const accessControlMaxAge = 'Access-Control-Max-Age';

const originHeader = 'origin';

const _defaultHeadersList = [
  'accept',
  'accept-encoding',
  'authorization',
  'content-type',
  'dnt',
  'origin',
  'user-agent',
];

const _defaultMethodsList = [
  'DELETE',
  'GET',
  'OPTIONS',
  'PATCH',
  'POST',
  'PUT',
];

typedef OriginChecker = bool Function(String origin);

bool allowAll(String origin) => true;

OriginChecker originOneOf(List<String> origins) =>
    (origin) => origins.contains(origin);

OriginChecker originOneOfPrefix(List<String> originPrefix) =>
    (origin) =>
        originPrefix.where((prefix) => origin.startsWith(prefix)).isNotEmpty;

Middleware corsHeaders({
  Map<String, List<String>>? headers,
  List<String>? allowHeaders,
  List<String>? exposeHeaders,
  OriginChecker originChecker = allowAll,
}) {
  final defaultHeadersMap = {
    // accessControlAllowOrigin: '*',
    accessControlExposeHeaders: [...?exposeHeaders].join(','),
    accessControlAllowCredentials: 'true',
    accessControlAllowHeaders: [
      ..._defaultHeadersList,
      ...?allowHeaders,
    ].join(','),
    accessControlAllowMethods: _defaultMethodsList.join(','),
    accessControlMaxAge: '86400',
  };
  final defaultHeaders = defaultHeadersMap.map(
    (key, value) => MapEntry(key, [value]),
  );

  return (Handler handler) {
    return (Request request) async {
      final origin = request.headers[originHeader];
      if (origin == null || !originChecker(origin)) {
        return handler(request);
      }
      final fullHeaders = <String, List<String>>{
        ...defaultHeaders,
        ...?headers,
        accessControlAllowOrigin: [origin],
      };

      if (request.method == 'OPTIONS') {
        return Response.ok(null, headers: fullHeaders);
      }

      final response = await handler(request);
      return response.change(headers: {...response.headersAll, ...fullHeaders});
    };
  };
  // return createMiddleware(
  //     requestHandler: updateRequest, responseHandler: updateResponse);
}
