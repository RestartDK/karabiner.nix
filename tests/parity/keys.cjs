const rejected = (fn) => {
  try {
    fn()
    return false
  } catch {
    return true
  }
}

module.exports = (k) => {
  const codes = [
    'stickyModifierKeyCodes',
    'modifierKeyCodes',
    'controlOrSymbolKeyCodes',
    'arrowKeyCodes',
    'letterKeyCodes',
    'numberKeyCodes',
    'functionKeyCodes',
    'keypadKeyCodes',
    'pcKeyboardKeyCodes',
    'internationalKeyCodes',
    'japaneseKeyCodes',
    'otherKeyCodes',
    'fromOnlyKeyCodes',
    'toOnlyKeyCodes',
  ]
  const constants = [
    ...codes,
    'pointingButtons',
    'fromAndToConsumerKeyCodes',
    'fromOnlyConsumerKeyCodes',
    'toOnlyConsumerKeyCodes',
    'modifierKeyAliases',
    'arrowKeyAliases',
    'controlOrSymbolKeyAliases',
    'namedMultiModifierAliases',
    'multiModifierAliases',
  ]
  const sideAliases = [
    'left⌘',
    'l⌘⇧',
    '<⌥',
    '‹⌃',
    'right⌥',
    'r⌃',
    '>⇧',
    '›⌘⌥⌃⇧',
    'r',
    'left',
    '⌘',
    'Hyper',
    'l⇪',
    'right_option',
  ]
  const from = (mandatory, optional) => k.map('a', mandatory, optional).build()[0].from.modifiers
  return {
    ...Object.fromEntries(constants.map((name) => [name, k[name]])),
    allKeys: codes.sort().flatMap((name) => k[name].map((key) => k.getKeyWithAlias(key))),
    keyAliases: [
      ...Object.keys(k.arrowKeyAliases).sort(),
      ...Object.keys(k.controlOrSymbolKeyAliases).sort(),
      '⇪',
      0,
      9,
      'l',
      'r',
      'r⌘',
      '‹⌃',
      'left⇧',
      '>⌥',
    ].map((key) => k.getKeyWithAlias(key)),
    exclusions: [
      k.getKeyWithAlias('→', ['right_arrow']),
      k.getKeyWithAlias(1, ['1']),
      k.getKeyWithAlias('r⌘', ['right_command']),
      k.getKeyWithAlias('escape', k.toOnlyKeyCodes),
    ],
    invalidKeys: ['', '⇧', 'unknown', '‹⌘⌥', '‹x', 'button2', 'menu_pick'].map((key) =>
      rejected(() => k.getKeyWithAlias(key)),
    ),
    excluded: rejected(() => k.getKeyWithAlias('vk_none', k.toOnlyKeyCodes)),
    sideDetection: sideAliases.map(k.isSideMultiModifierAlias),
    sideParsing: sideAliases.map(k.parseSideMultiModifierAlias),
    aliases: [
      ...Object.keys(k.modifierKeyAliases).sort(),
      ...Object.keys(k.multiModifierAliases).sort(),
    ].map(k.parseModifierParam),
    empty: [
      k.parseModifierParam(),
      k.parseModifierParam(''),
      k.parseModifierParam({}),
      k.parseModifierParam([]),
      k.parseFromModifierParams(),
      k.parseFromModifierParams({}),
      k.parseFromModifierParams('l'),
    ],
    arrays: [
      ['right_command', '⌥'],
      ['l⌘', '⌥', 'l', ''],
      ['‹⌘', '›⌥⌃'],
      ['r⇧', 'Hyper', '⌘⌃'],
      ['fn', '⇪', '⌘', '⌘'],
    ].map(k.parseModifierParam),
    sides: [
      { left: '⌥' },
      { left: '⌥', right: '⌃⇧' },
      { l: '⌘', r: '⌥⌃' },
      { left: 'SuperHyper', right: ['fn', '⇪', 'right_option', '⌘'] },
      { left: 'win' },
      { left: 'r⌘', l: '⌃', right: { l: '⇧' } },
    ].map(k.parseModifierParam),
    fromParams: [
      k.parseFromModifierParams('⌘'),
      k.parseFromModifierParams(null, { right: '⌥' }),
      k.parseFromModifierParams('left_option', ['right_command', 'right_shift']),
      k.parseFromModifierParams('l⌘', ['‹⌘', '›⌥⌃']),
      k.parseFromModifierParams('any', 'any'),
    ],
    overloads: [
      null,
      '',
      'any',
      'optionalAny',
      '?any',
      '??',
      '?⌘⌥',
      '?‹⌘⌥',
      '?r⇧',
      '?⇪',
      '?',
      { optional: 'any' },
      { optional: '⌘⌥' },
      { optional: { left: 'Meh' } },
    ].map((value) => from(value)),
    twoArguments: [from('⌘⌥', '⌃'), from('', '⌘'), from(null, 'any'), from('?⌘', 'any')],
    invalidOptional: ['?⌘⌥x', '?Hyper', '?shift'].map((m) => rejected(() => from(m))),
  }
}
