#!/usr/bin/env node
// Compare independent Nix expressions with live karabiner.ts calls, not snapshots.
const assert = require('node:assert/strict')
const { readdirSync, readFileSync } = require('node:fs')
const { join } = require('node:path')
const [reference, results, version] = process.argv.slice(2)
const oracle = require(reference)
const topics = readdirSync(join(__dirname, 'parity'))
  .filter((f) => f.endsWith('.cjs'))
  .map((f) => f.slice(0, -4))
const seen = new Set()
const k = new Proxy(oracle, {
  get(target, prop) {
    assert.ok(Object.hasOwn(target, prop), 'Unknown karabiner.ts export: ' + String(prop))
    seen.add(prop)
    return target[prop]
  },
})

async function compare() {
  const actual = JSON.parse(readFileSync(results))
  assert.deepEqual(Object.keys(actual).sort(), topics.sort(), 'Mismatched parity suites')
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
