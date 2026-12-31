#!/usr/bin/env bash

set -euo pipefail

readonly REPOSITORY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly RUNTIME_PATHS=(
  "${REPOSITORY_ROOT}/bin/internal"
  "${REPOSITORY_ROOT}/packages/flutter_tools/lib"
  "${REPOSITORY_ROOT}/packages/flutter_tools/gradle"
  "${REPOSITORY_ROOT}/packages/flutter_tools/pubspec.yaml"
)

if rg -n -i 'shorebirdtech|shorebird\.dev' "${RUNTIME_PATHS[@]}"; then
  printf '%s\n' 'error: Flutter runtime/build sources reference Shorebird network hosts' >&2
  exit 1
fi

if rg -q -F 'shorebird_build_trace:' "${REPOSITORY_ROOT}/packages/flutter_tools/pubspec.yaml"; then
  rg -q -F 'https://github.com/szyijia/patchwing.git' \
    "${REPOSITORY_ROOT}/packages/flutter_tools/pubspec.yaml"
fi
rg -q -F 'https://cdn.patchwing.net/patchwing/branded-v2' \
  "${REPOSITORY_ROOT}/packages/flutter_tools/lib/src/cache.dart"
if [[ -f "${REPOSITORY_ROOT}/packages/flutter_tools/gradle/src/main/kotlin/FlutterPluginConstants.kt" ]]; then
  rg -q -F 'https://cdn.patchwing.net/patchwing/branded-v2' \
    "${REPOSITORY_ROOT}/packages/flutter_tools/gradle/src/main/kotlin/FlutterPluginConstants.kt"
elif [[ -f "${REPOSITORY_ROOT}/packages/flutter_tools/gradle/src/main/groovy/flutter.groovy" ]]; then
  rg -q -F 'https://cdn.patchwing.net/patchwing/branded-v2' \
    "${REPOSITORY_ROOT}/packages/flutter_tools/gradle/src/main/groovy/flutter.groovy"
else
  printf '%s\n' 'error: neither FlutterPluginConstants.kt nor flutter.groovy found' >&2
  exit 1
fi

printf '%s\n' 'Patchwing Flutter source verification passed.'
