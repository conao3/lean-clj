#!/usr/bin/env bash
# Diff-test: run LeanCljTest.Vectors.report on the native C backend and on the
# generated Clojure, and compare the output.
set -euo pipefail
ulimit -s 65536
lake build lean-clj oracle LeanCljTest
mkdir -p test-out/lean_clj_test
.lake/build/bin/lean-clj module generate-namespace \
  --module-name LeanCljTest.Vectors --namespace lean-clj-test.vectors \
  --roots LeanCljTest.Vectors.report --search-path .lake/build/lib/lean \
  --output-file test-out/lean_clj_test/vectors.clj --output text
.lake/build/bin/oracle > test-out/oracle.txt
clojure -M:test-out -e "(require 'lean-clj-test.vectors) (println (lean-clj-test.vectors/report nil)) (shutdown-agents)" > test-out/clojure.txt
diff -u test-out/oracle.txt test-out/clojure.txt
echo "diff-test: $(wc -l < test-out/oracle.txt) lines match"

# A public export may share its name with a core macro, function, or reader token.
.lake/build/bin/lean-clj module generate-namespace \
  --module-name LeanCljTest.Names --namespace lean-clj-test.names \
  --roots LeanCljTest.Names.declare LeanCljTest.Names.force LeanCljTest.Names.let LeanCljTest.Names.nil \
          LeanCljTest.Names.force \
  --search-path .lake/build/lib/lean --output-file test-out/lean_clj_test/names.clj --output text \
  > test-out/names.txt
test "$(grep -c '^force[[:space:]]' test-out/names.txt)" -eq 1
clojure -M:test-out -e "(require '[lean-clj-test.names :as n])
  (assert (= [7 8 8 5 8] [(n/declare) (n/force) (n/let 0) (n/let 5) (n/lean-nil)]))"

# Kebab-case names can collide. Report both roots before writing any output.
collision="$(mktemp -d test-out/export-collision.XXXXXX)"
trap 'rm -r -- "$collision"' EXIT
code=0
.lake/build/bin/lean-clj module generate-namespace \
  --module-name LeanCljTest.Names --namespace lean-clj-test.names \
  --roots LeanCljTest.Names.camelCase LeanCljTest.Names.camelCASE \
  --search-path .lake/build/lib/lean --output-file "$collision/names.clj" \
  > "$collision/stdout" 2> "$collision/stderr" || code=$?
test "$code" -eq 254
grep -q "Clojure export name 'camel-case'.*LeanCljTest.Names.camelCase.*LeanCljTest.Names.camelCASE" "$collision/stderr"
test ! -e "$collision/names.clj"
echo "CLI export regression checks passed"
