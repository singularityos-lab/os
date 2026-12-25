#!/bin/bash

set -euo pipefail

FOUNDATION_VERIFY_SDK=${FOUNDATION_VERIFY_SDK:-}

build="$1/build"
rec="$build/.recipe-hashes"
mkdir -p "$build"

pkgs=$(grep -L 'SITE_METHOD = local' package/*/*.mk | xargs -n1 dirname | xargs -n1 basename | sort -u)

# A package compiled for the target by Foundation is rebuilt with its compiler too.
recipe() {
	{
		find "package/$1" -type f | sort | xargs cat
		if grep -qsE 'FOUNDATION_(TARGET_ENV|VERIFY_SDK)' "package/$1/$1.mk"; then
			cat package/foundation/*
			echo "${FOUNDATION_VERIFY_SDK##*/}"
		fi
	} | sha256sum | cut -c1-16
}

if [ ! -e "$rec" ]; then
	git fetch --quiet --depth=1 origin main
	base=$(mktemp -d)
	git archive FETCH_HEAD package | tar -x -C "$base"
	for p in $pkgs; do
		[ -d "$base/package/$p" ] || continue
		echo "$p $(cd "$base" && recipe "$p")" >> "$rec"
	done
	rm -rf "$base"
fi

for p in $pkgs; do
	h=$(recipe "$p")
	grep -qx "$p $h" "$rec" && continue
	echo "recipe of $p changed: rebuilding it"
	for d in "$build/$p"-* "$build/host-$p"-*; do
		[ -e "$d" ] || continue
		other=false
		for q in $pkgs; do
			[ "$q" = "$p" ] && continue
			case "$q" in "$p"-*) case "$d" in "$build/$q"-* | "$build/host-$q"-*) other=true ;; esac ;; esac
		done
		[ "$other" = true ] || rm -rf "$d"
	done
	sed -i "/^$p /d" "$rec"
	echo "$p $h" >> "$rec"
done
