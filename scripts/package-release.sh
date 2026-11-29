#!/usr/bin/env bash
set -euo pipefail

version=${1:-}
if [[ ! "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.+-]+)?$ ]]; then
  echo "Usage: $0 vMAJOR.MINOR.PATCH [output-directory]" >&2
  exit 2
fi

output_dir=$(realpath -m -- "${2:-dist}")
cd "$(dirname "${BASH_SOURCE[0]}")/.."
target=x86_64-unknown-linux-gnu
archive="surf-ace-compositor-$version-$target"
export SOURCE_DATE_EPOCH
SOURCE_DATE_EPOCH=$(git show -s --format=%ct HEAD)
export LC_ALL=C TZ=UTC

# Keep the build directory paths out of the packaged binary.
export RUSTFLAGS="--remap-path-prefix=$PWD=/source --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=/cargo"
cargo build --release --locked --target "$target" --bin surf-ace-compositor
target_dir=${CARGO_TARGET_DIR:-target}

staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
install -d -m 0755 "$staging/$archive" "$output_dir"
install -m 0755 "$target_dir/$target/release/surf-ace-compositor" scripts/launch-host-seatd.sh "$staging/$archive/"
install -m 0644 packaging/{surf-ace-compositor.service,compositor.env.example,README.txt} LICENSE "$staging/$archive/"

tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner \
  -C "$staging" -cf - "$archive" | gzip -n > "$output_dir/$archive.tar.gz"
(cd "$output_dir" && sha256sum "$archive.tar.gz" > SHA256SUMS && sha256sum -c SHA256SUMS)
