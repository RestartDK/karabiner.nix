const { chmodSync, copyFileSync, mkdtempSync, readFileSync, rmSync } = require('node:fs')
const { tmpdir } = require('node:os')
const { join } = require('node:path')

module.exports = async (k) => {
  const dir = mkdtempSync(join(tmpdir(), 'karabiner-parity-'))
  const profile = join(dir, 'profile.json'),
    global = join(dir, 'global.json')
  const input = join(__dirname, 'profiles.json')
  try {
    for (const file of [profile, global]) {
      copyFileSync(input, file)
      chmodSync(file, 0o600)
    }
    k.writeToProfile(
      { name: 'first', karabinerJsonPath: profile },
      [k.rule('new').manipulators([k.map('a').to('b')])],
      {},
      { simple_modifications: [k.map('x').to('y')] },
    )
    k.writeToGlobal({ check_for_updates_on_startup: false }, global)
    // These functions return void before their asynchronous writes finish.
    await new Promise((resolve) => process.once('beforeExit', resolve))
    return {
      global: JSON.parse(readFileSync(global)),
      profile: JSON.parse(readFileSync(profile)),
      fromFile: k.importJson(join(__dirname, 'import.json')).build(),
      fromProfile: k.importProfile('first', input).build(),
    }
  } finally {
    rmSync(dir, { recursive: true, force: true })
  }
}
