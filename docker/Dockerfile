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
#FROM gcr.io/distroless/base-debian12
FROM gcr.io/distroless/base-debian12@sha256:fabbf1c0c357a3d42550111351daed089b20a2c954df13ee2fcff60602515e84

HEALTHCHECK --interval=10s --timeout=3s --start-period=2s CMD ["/authpass_backend.exe", "healthcheck"]

COPY --from=build /src/authpass_backend.exe /
COPY --from=build /etc/ssl /etc/ssl
COPY --from=build /usr/share/ca-certificates /usr/share/ca-certificates

CMD ['/authpass_backend.exe', 'serve']
