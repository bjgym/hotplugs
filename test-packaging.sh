#!/bin/sh
set -eu
root=$(pwd)
testdir=$(mktemp -d)
trap 'cd "$root"; rm -f "$testdir"/charts/sample/Chart.yaml "$testdir"/third-charts.tar.gz "$testdir"/out/*.tgz "$testdir"/errors "$testdir"/bin/wget; rmdir "$testdir"/charts/sample "$testdir"/charts "$testdir"/out "$testdir"/bin "$testdir"' EXIT
cd "$testdir"
mkdir -p charts/sample out bin
export CHART_DEST="$PWD/out" REQUIRED_CHARTS=sample DOWNLOAD_CHARTS=false
printf 'apiVersion: v2\nname: sample\nversion: 1.0.0\n' >charts/sample/Chart.yaml
sh "$root/compress.sh"
sh "$root/install_hotplug.sh"
test -s out/sample-1.0.0.tgz
before=$(cksum third-charts.tar.gz)
echo 'broken chart' > charts/sample/Chart.yaml
if sh "$root/compress.sh" 2>errors; then exit 1; fi
grep 'charts/sample' errors
test "$before" = "$(cksum third-charts.tar.gz)"
if REQUIRED_CHARTS=missing sh "$root/install_hotplug.sh" 2>errors; then exit 1; fi
grep 'Missing required chart missing' errors
echo bad >third-charts.tar.gz
if sh "$root/install_hotplug.sh" 2>errors; then exit 1; fi
grep 'Invalid chart archive' errors
printf '#!/bin/sh\nexit 1\n' >bin/wget
chmod +x bin/wget
if PATH="$PWD/bin:$PATH" DOWNLOAD_CHARTS=true DOWNLOAD_URL=http://127.0.0.1:1 sh "$root/install_hotplug.sh" 2>errors; then exit 1; fi
grep 'Cannot download charts' errors
