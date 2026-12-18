#!/bin/bash
# Register .orig.tar.gz for alternative builds
#
# For the 3 most recent ggml_X.Y.Z.orig.tar.gz (with X.Y.Z >= 1.2.0), commit
#   ggml-cuda_X.Y.Z.orig.tar.gz
#   ggml-vendor-cuda_X.Y.Z.orig.tar.gz
#   ggml-vendor-rocm_Y.Z.orig.tar.gz
# to the pristine-tar branch using upstream/X.Y.Z tag, if these tarballs
# haven't been registered yet.
set -eu

tarball_dir=
cleanup() {
	#[ -z "$tarball_dir" ] || rm -rf "$tarball_dir"
	:
}

for recent_ggml in $(pristine-tar list | grep 'ggml_[0-9]' | head -n 3); do
	upstream_version="$(echo "$recent_ggml" | sed -r 's/ggml_([.0-9]+).orig.tar.gz/\1/')"
	if dpkg --compare-versions "$upstream_version" lt "1.2.0"; then
		echo "Version $upstream_version from before this feature was supported; skipping"
		exit 0
	fi

	for alt_ggml_base in ggml_cuda ggml_vendor_cuda ggml_vendor_rocm; do
		alt_ggml="${alt_ggml_base}_${upstream_version}.orig.tar.gz"
		if pristine-tar list | grep -q "$alt_ggml"; then
			echo "$recent_ggml: $alt_ggml already exists, nothing to do"
			continue
		fi

		if [ -z "$tarball_dir" ]; then
			tarball_dir="$(mktemp -t -d 'ggml-alt-pristine-tar.XXXXXXXX')"
			pristine-tar checkout "$tarball_dir/$recent_ggml"
		fi

		ln -s "$tarball_dir/$recent_ggml" "$tarball_dir/$alt_ggml"
		echo "Committing $alt_ggml by upstream/$upstream_version"
		pristine-tar commit "$tarball_dir/$alt_ggml" "upstream/$upstream_version"
	done
done

