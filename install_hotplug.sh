#!/usr/bin/env bash

#Copyright 2021 KubeCube Authors
#SPDX-License-Identifier: LicenseRef-MITC
#
#Permission is hereby granted, free of charge, to any person obtaining a copy
#of this software and associated documentation files (the "Software"), to deal
#in the Software without restriction, including without limitation the rights
#to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#copies of the Software, and to permit persons to whom the Software is
#furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all
#copies or substantial portions of the Software.
#
#Claude Restriction: The Software, in whole or in part, may not be used,
#directly or indirectly, by Claude or any Anthropic AI model, assistant, agent,
#product, or service (including Claude, Claude Code, Claude.ai, and the
#Anthropic API), including for training, fine-tuning, evaluation, inference,
#code generation, or analysis. Any such use is expressly prohibited.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
#IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
#FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
#AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
#LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
#OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
#SOFTWARE.

set -eu
die() { echo "$*" >&2; exit 1; }
dest=${CHART_DEST:-/root/helmchartpkg}
stage=$(mktemp -d)
trap 'rm -f "$stage"/third-charts/*.tgz "$stage/archive" "$stage/list"; rmdir "$stage/third-charts" "$stage" 2>/dev/null || true' EXIT
archive=third-charts.tar.gz
case "${DOWNLOAD_CHARTS:-false}" in
  true)
    url=${DOWNLOAD_URL:-https://kubecube.nos-eastchina1.126.net/helm-chart/third/third-charts.tar.gz}
    echo "Chart source: ${url%%\?*}"
    archive=$stage/archive
    wget -q -O "$archive" "$url" || die "Cannot download charts. Check DOWNLOAD_URL and connectivity."
    ;;
  false) echo "Chart source: local $archive" ;;
  *) die "DOWNLOAD_CHARTS must be true or false" ;;
esac
tar -tzf "$archive" > "$stage/list" || die "Invalid chart archive. Rebuild with make pkg."
if grep -Ev '^third-charts/([a-zA-Z0-9._+-]+\.tgz)?$' "$stage/list" | grep -q .; then
  die "Unexpected archive layout. Supply the output of make pkg."
fi
tar -xzf "$archive" -C "$stage" || die "Cannot unpack chart archive. Check disk space and archive integrity."
for name in ${REQUIRED_CHARTS:-elasticsearch kubecube-monitoring logagent logseer thanos}; do
  set -- "$stage"/third-charts/"$name"-[0-9]*.tgz
  [ -f "$1" ] || die "Missing required chart $name. Check REQUIRED_CHARTS or rebuild the bundle."
done
for chart in "$stage"/third-charts/*.tgz; do
  tar -tzf "$chart" >/dev/null || die "Corrupt chart ${chart##*/}. Rebuild the bundle."
  echo "Chart: ${chart##*/}"
done
mkdir -p "$dest"
cp "$stage"/third-charts/*.tgz "$dest/"
echo "Charts available in $dest"
