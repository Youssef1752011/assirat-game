#!/bin/bash
# Assirat installer for Ubuntu, Debian and Mint. Downloads the package, checks it, installs it and opens the game.
#   curl -fsSL <address>/install.sh | bash
set -euo pipefail
main() {
	local base="${ASSIRAT_BASE:-https://raw.githubusercontent.com/Youssef1752011/assirat-game/main}" t
	die() { echo "Assirat: $*" >&2; exit 1; }
	[ "$(uname -s)/$(uname -m)" = Linux/x86_64 ] || die "this package needs 64-bit Linux on an Intel or AMD PC."
	command -v apt-get >/dev/null || die "this installer needs Ubuntu, Debian or Mint."
	t="$(mktemp -d)"; trap "rm -rf '$t'" EXIT; chmod 755 "$t"
	echo "Downloading Assirat (about 190 MB)"
	# The package is stored in parts (GitHub allows 100 MB per file). PARTS lists them in order.
	local p; curl -fsSL --retry 3 -o "$t/parts" "$base/PARTS" && curl -fsSL --retry 3 -o "$t/sums" "$base/SHA256SUMS" || die "the download failed. Check the connection and run it again."
	while read -r p; do
		[[ "$p" =~ ^[A-Za-z0-9._/-]+$ ]] || continue
		curl -fL --retry 3 --progress-bar -o "$t/part" "$base/$p" </dev/null && cat "$t/part" >> "$t/assirat.deb" || die "the download failed. Check the connection and run it again."
	done < "$t/parts"; rm -f "$t/part"
	(cd "$t" && grep -E '[ *]assirat\.deb$' sums | sha256sum -c --status -) || die "the download is damaged. Run it again."
	chmod 644 "$t/assirat.deb"
	echo "Installing (asks for your password)"
	if [ "$(id -u)" = 0 ]; then apt-get install -y "$t/assirat.deb" </dev/null
	else sudo apt-get install -y "$t/assirat.deb"; fi
	echo "Done. Next time, open Assirat from your apps or type: assirat"
	if [ "$(id -u)" != 0 ] && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then (setsid assirat >/dev/null 2>&1 &); fi
}
main "$@"
