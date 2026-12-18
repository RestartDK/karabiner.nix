module.exports = (k) => {
  const condition = k.ifApp('app')
  const rule = k
    .rule('old', condition)
    .description('new')
    .condition(k.ifVar('n').unless())
    .manipulators([k.map('a').condition(k.ifEventChanged()).to('b'), k.mapDoubleTap('c').to('d')])
    .manipulators({ e: k.toKey('f') })
  const shared = k.withCondition(
    condition,
    k.ifVar('n'),
  )([k.mapDoubleTap('a').to('b'), k.map('m').to('n')])
  return {
    parameters: k.defaultComplexModificationsParameters,
    complex: k.complexModifications([rule, { description: 'empty', manipulators: [] }], {
      'basic.to_if_alone_timeout_milliseconds': 555,
      'double_tap.delay_milliseconds': 250,
      'layer.delay_milliseconds': 300,
    }),
    helpers: k.complexModifications([
      k
        .rule('group')
        .manipulators([
          shared,
          k.withModifier('⌘⌥', 'any')([k.map('x', '⌘', '⌃').to('y'), k.map('a', 'any').to('b')]),
          k.withMapper(['s', 'd'])((key, index) => k.map(key).to(index)),
          k.withMapper({ x: 'y', z: 'a' })((key, value) => k.map(key).to(value)),
          k.withModifier('optionalAny')({ a: k.toKey('b') }),
        ]),
    ]),
  }
}
