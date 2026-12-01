#!/usr/bin/env bash
# Reproduces the scala-maven-plugin part alone, with the build cache disabled:
# after the output directory is removed, the plugin compiles nothing.
set -u
cd "$(dirname "$0")"
MVN="${MVN:-mvn}"

classes() { find target/classes -name '*.class' 2>/dev/null | wc -l | tr -d ' '; }
report() {
  echo "    class files in target/classes: $(classes)"
  echo "    other files in target/classes: $(find target/classes -type f ! -name '*.class' 2>/dev/null | wc -l | tr -d ' ')"
  echo "    marker:                        $(ls target/*.timestamp 2>/dev/null || echo none)"
}

rm -rf target

echo "1. Compile (Scala compiles and writes its marker)"
"$MVN" -B -q compile -Dmaven.build.cache.enabled=false
report

echo "2. Remove target/classes, keep the marker"
rm -rf target/classes

echo "3. Compile again"
"$MVN" -B compile -Dmaven.build.cache.enabled=false | grep -E 'Nothing to compile|compiling|Compiling|BUILD'
report

if [ "$(classes)" -eq 0 ]; then
  echo "REPRODUCED: the module has no classes"
  exit 1
fi
echo "not reproduced"
