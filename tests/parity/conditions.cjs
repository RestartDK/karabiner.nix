module.exports = (k) => {
  const custom = new k.ConditionBuilder({ type: 'variable_if', name: 'typing', value: true })
  const devices = [{ vendor_id: 123 }, { product_id: 45, is_keyboard: true }]
  const cases = [
    k.ifVar('layer'),
    k.ifVar('mode', 'insert', 'text'),
    k.ifApp(/^com\.example/),
    k.ifApp({ bundle_identifiers: ['foo', 'bar'], file_paths: [/bin\.app$/] }),
    k.ifDevice(devices[0]),
    k.ifDeviceExists(devices, 'plugged in'),
    k.ifKeyboardType(['iso', 'ansi']),
    k.ifInputSource({ language: 'ja' }),
    k.ifEventChanged(),
    k.ifEventChanged(false),
    k.ifExpression('system.now.milliseconds < timeout'),
    custom,
  ]
  return {
    accessibility: k.accessibilityVariable,
    builder: [k.isConditionBuilder(custom), k.isConditionBuilder(custom.build())],
    positive: cases.map(k.buildCondition),
    negative: cases.map((c) => c.unless().build()),
    twice: cases.map((c) => c.unless().unless().build()),
    raw: k.buildCondition(custom.build()),
  }
}
