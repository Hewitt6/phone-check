#!/bin/bash
# run.sh <plan> : one plan on one simulated iPhone. The page is the public one; what lies in pages/<name> replaces its files (a build that is not published yet)
set -u; cd "$(dirname "$0")"; PLAN="$1"; mkdir -p "out/$PLAN" _pages
{ sw_vers; xcodebuild -version; sysctl -n machdep.cpu.brand_string hw.memsize; } > "out/$PLAN/machine.txt" 2>&1
for g in $(grep -oE '^(open) /[a-z-]+' "plans/$PLAN.txt" | sed 's#open /##' | sort -u); do
  repo=$(node -p "JSON.parse(require('fs').readFileSync('pages.json','utf8'))['$g'] || ''"); if [ -n "$repo" ]; then git clone -q --depth 1 --single-branch "https://github.com/Hewitt6/$repo" "_pages/$g"; else mkdir -p "_pages/$g"; fi
  [ -d "pages/$g" ] && cp -R "pages/$g/." "_pages/$g/"; shasum -a 256 "_pages/$g/index.html" | cut -c1-16 >> "out/$PLAN/machine.txt"
done
xcodebuild build-for-testing -quiet -project hand/Touch.xcodeproj -scheme Hand -destination 'generic/platform=iOS Simulator' -derivedDataPath _build ARCHS=arm64 COMPILER_INDEX_STORE_ENABLE=NO > "out/$PLAN/build.txt" 2>&1 || { tail -40 "out/$PLAN/build.txt"; exit 1; }
case "$PLAN" in x27-*) V='27-2';; *) V='26-[0-9]+';; esac # x27-...: the iOS that people have in December 2026
RT=$(xcrun simctl list runtimes | grep -oE "com\.apple\.CoreSimulator\.SimRuntime\.iOS-$V" | sort -t- -k3 -n | tail -1); TYPE="${PHONE:-iPhone-17}"
export DEVICE=$(xcrun simctl create phone "com.apple.CoreSimulator.SimDeviceType.$TYPE" "$RT"); echo "$RT $TYPE $DEVICE" | tee -a "out/$PLAN/machine.txt"
time xcrun simctl bootstatus "$DEVICE" -b | tail -3
node phone.mjs "$PLAN"; for f in out/"$PLAN"/*.jpg; do [ -f "$f" ] && sips -Z 1100 "$f" >/dev/null 2>&1; done; ls -la "out/$PLAN"
