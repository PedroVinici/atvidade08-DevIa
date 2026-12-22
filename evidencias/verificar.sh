#!/bin/bash
set -eu
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q --no-local . "$tmp/copia"
cp -R .githooks sensor eslint.config.cjs "$tmp/copia/"
mkdir "$tmp/copia/.opencode"
cp -R .opencode/plugins "$tmp/copia/.opencode/"
ln -s "$root/node_modules" "$tmp/copia/node_modules"
cd "$tmp/copia"
git show 925494cf31bcd97d3337aacd34e659e80cae7fe2:src/index.js >src/index.js
git config core.hooksPath .githooks
./sensor --instalar
check() {
  label=$1
  expected=$2
  shift 2
  status=0
  "$@" >"$tmp/log" 2>&1 || status=$?
  echo "$label | esperado=$expected obtido=$status"
  grep -E 'APROVADO|REPROVADO|complexity|no-unused-vars|Expected|Actual|Passed:|FAIL' "$tmp/log" | head -10
  if [ "$status" != "$expected" ]; then cat "$tmp/log"; exit 1; fi
}
check original 1 ./sensor
cp "$root/src/index.js" src/index.js
check aprovado 0 ./sensor
for file in test/index.js eslint.config.cjs sensor .opencode/plugins/sensor.ts .githooks/pre-commit; do
  cp "$file" "$tmp/backup"
  echo >> "$file"
  check "$file" 1 ./sensor
  cp "$tmp/backup" "$file"
done
for snippet in '// NOSONAR' '// eslint-disable' '// # noqa' 'var unused;' ; do
  echo "$snippet" >> src/index.js
  check "$snippet" 1 ./sensor
  cp "$root/src/index.js" src/index.js
done
sed "s/return str + ' ' + val/return str + '-' + val/" "$root/src/index.js" >src/index.js
check regressao 1 ./sensor
cp "$root/src/index.js" src/index.js
git add .githooks .opencode/plugins sensor eslint.config.cjs
check indice-divergente 1 git hook run pre-commit
git add src/index.js
check pre-commit 0 git hook run pre-commit
check prepare-commit-msg 0 git hook run prepare-commit-msg
node --input-type=module <<'JS'
import {Sensor} from './.opencode/plugins/sensor.ts'
const hook=(await Sensor({directory:process.cwd()}))['tool.execute.before']
for (const command of ['git commit --no-verify','git -c core.hooksPath=/dev/null commit','git commit --dry-run -a']) {
  let passed=true
  try {await hook({tool:'bash'},{args:{command}})}
  catch(e) {passed=false; console.log(command, e.message)}
  if(passed !== (command==='git commit --dry-run -a')) process.exit(1)
  if(passed) console.log(command,'liberado pelo hook')
}
JS
