#!/usr/bin/env sh
set -e
APP=nats-server
MIRROR=https://github.com/nats-io/${APP}/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT INT TERM

dl()
{
    ver=$1
    lchecksums=$2
    os=$3
    arch=$4
    archive_type=${5:-tar.gz}
    platform="${os}-${arch}"
    file="${APP}-${ver}-${platform}.${archive_type}"
    url="${MIRROR}/${ver}/${file}"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lchecksums")
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for $file in SHA256SUMS of $ver" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    url="${MIRROR}/${ver}/SHA256SUMS"
    lchecksums="${DIR}/${APP}-${ver}-SHA256SUMS"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$url"
    printf "  # %s\n" "$url"
    printf "  %s:\n" "$ver"
    dl "$ver" "$lchecksums" darwin amd64
    dl "$ver" "$lchecksums" darwin arm64
    dl "$ver" "$lchecksums" linux 386
    dl "$ver" "$lchecksums" linux amd64
    dl "$ver" "$lchecksums" linux arm6
    dl "$ver" "$lchecksums" linux arm64
    dl "$ver" "$lchecksums" linux arm7
    dl "$ver" "$lchecksums" windows 386 zip
    dl "$ver" "$lchecksums" windows amd64 zip
}

for v in "${@:-v2.15.3}"; do
    dl_ver "$v"
done
