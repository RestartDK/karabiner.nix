#!/usr/bin/env node
// Compare independent Nix expressions with live karabiner.ts calls, not snapshots.
const assert = require('node:assert/strict')
const { execFileSync } = require('node:child_process')
const { readdirSync, readFileSync } = require('node:fs')
const { join, dirname } = require('node:path')
const oracle = require('karabiner.ts')
const version = require('../package.json').devDependencies['karabiner.ts']
const reference = require(join(dirname(require.resolve('karabiner.ts')), '..', 'package.json'))
assert.equal(reference.version, version, 'Use npm ci before running parity')
process.chdir(join(__dirname, '..'))
const selected = process.argv.slice(2)
const files = readdirSync('tests/parity')
  .filter((f) => f.endsWith('.cjs'))
  .map((f) => f.slice(0, -4))
for (const name of selected) assert.ok(files.includes(name), 'Unknown parity suite: ' + name)
const seen = new Set()
const k = new Proxy(oracle, {
  get(target, prop) {
    assert.ok(Object.hasOwn(target, prop), 'Unknown karabiner.ts export: ' + String(prop))
    seen.add(prop)
    return target[prop]
  },
})

function evaluate() {
  if (process.env.KARABINER_RESULTS) return JSON.parse(readFileSync(process.env.KARABINER_RESULTS))
  const { rev } = JSON.parse(readFileSync('flake.lock')).nodes.nixpkgs.locked
  const expression = `let
    lib = (builtins.getFlake "github:NixOS/nixpkgs/${rev}").lib;
    k = import ./lib { inherit lib; };
  in import ./tests/parity.nix { inherit k lib; topics = [ ${selected.map((s) => JSON.stringify(s)).join(' ')} ]; }`
  return JSON.parse(
    execFileSync('nix', ['eval', '--impure', '--json', '--expr', expression], {
      encoding: 'utf8',
      maxBuffer: 32 * 1024 * 1024,
      stdio: ['ignore', 'pipe', 'inherit'],
    }),
  )
}

async function compare() {
  const actual = evaluate()
  const topics = selected.length ? selected : files
  assert.deepEqual(Object.keys(actual).sort(), [...topics].sort(), 'Mismatched parity suites')
  let count = 0
  for (const topic of topics) {
    const expected = JSON.parse(JSON.stringify(await require('./parity/' + topic + '.cjs')(k)))
    assert.deepEqual(Object.keys(actual[topic]).sort(), Object.keys(expected).sort(), topic)
    for (const [name, value] of Object.entries(expected)) {
      try {
        assert.deepEqual(actual[topic][name], value)
      } catch (error) {
        console.error('Mismatch: ' + topic + '.' + name)
        throw error
      }
      count++
    }
    console.log(topic + ': ' + Object.keys(expected).length + ' cases passed')
  }
  const exportsList = Object.keys(oracle)
  console.log(
    `${count} cases; ${seen.size}/${exportsList.length} karabiner.ts ${version} exports exercised`,
  )
  if (!selected.length)
    assert.deepEqual(
      exportsList.filter((name) => !seen.has(name)),
      [],
      'Missing public API coverage',
    )
}
compare().catch((error) => {
  console.error(error)
  process.exitCode = 1
})
