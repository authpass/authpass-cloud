# Dockerfile must be run in root directory of project
# or better yet with the docker-compose.yaml

FROM dart:3.14.3@sha256:31b42c0bb0560957418577584c6f4d58f18dd418732a44e44e37b87799e67222 AS build

ARG buildnumber
ARG hostinfo

WORKDIR /src/packages/authpass_cloud_backend
COPY ./ /src

RUN dart pub get --enforce-lockfile
RUN dart compile exe \
    -o /src/authpass_backend.exe \
    --define=BUILD_DATE="`date +%Y-%m-%d_%H%M%S`" \
    --define=BUILD_NUMBER="$buildnumber" \
    --define=HOST="$hostinfo" \
    bin/authpass_backend.dart

# alpine:3.12.0
#FROM alpine@sha256:a15790640a6690aa1730c38cf0a440e2aa44aaca9b0e8931a9f2b0d7cc90fd65
# Debian 12 only runs on Docker 20.10.10 or later. Older versions block the
# clone3 call of its glibc, so Dart crashes with "Could not start thread".
# arm64 executables do not run on Debian 11, build with --platform linux/amd64.
#FROM gcr.io/distroless/base-debian11
FROM gcr.io/distroless/base-debian11@sha256:ac69aa622ea5dcbca0803ca877d47d069f51bd4282d5c96977e0390d7d256455

HEALTHCHECK --interval=10s --timeout=3s --start-period=2s CMD ["/authpass_backend.exe", "healthcheck"]

COPY --from=build /src/authpass_backend.exe /
COPY --from=build /etc/ssl /etc/ssl
COPY --from=build /usr/share/ca-certificates /usr/share/ca-certificates

CMD ['/authpass_backend.exe', 'serve']
