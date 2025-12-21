#!/bin/sh
set -e
set -x

TARGETPLATFORM=$1
shift

docker buildx build --platform $TARGETPLATFORM . "$@"
