module.exports = (k) => {
  const one = (builder) => builder.build()[0]
  const rejects = (fn) => {
    try {
      fn()
      return false
    } catch (error) {
      return error instanceof Error
    }
  }
  const raw = { key_code: 33, integer_value: 0, modifiers: { optional: ['any'] } }
  const custom = {
    software_function: {
      open_application: {
        frontmost_application_history_index: 1,
        frontmost_application_history_exclusion_bundle_identifiers: ['^com.apple.finder$'],
      },
    },
    conditions: [k.ifVar('active').build()],
    repeat: false,
  }
  const rawBasic = { type: 'basic', from: raw, to: [custom] }
  const keyMap = {
    '/': k.toKey('escape'),
    3: [k.toKey(4), k.toKey(5)],
    1: k.toKey(2),
    a: k.toKey('⇥'),
  }
  const chordOptions = {
    detect_key_down_uninterruptedly: true,
    key_down_order: 'strict',
    key_up_order: 'strict_inverse',
    key_up_when: 'all',
    to_after_key_up: [k.toSetVar('released', true)],
  }
  const contextual = [
    k.mapDoubleTap('q').to('escape'),
    k.mapDoubleTap('w', 110).to('tab'),
    k.mapDoubleTap('e', 0).to('spacebar'),
  ]
  const context = { 'double_tap.delay_milliseconds': 314 }
  const invalidSimple = [
    k.map(1),
    k.map(1).toIfAlone(2),
    k.map(1).to(2).toIfHeldDown(3),
    k.map(1).to(2).toAfterKeyUp(3),
    k.map(1).to(2).description('test'),
    k.map(1).to(2).parameters({ 'basic.to_if_alone_timeout_milliseconds': 500 }),
    k.map(1).to(2).condition(k.ifVar('on')),
    k.mouseMotionToScroll(),
    k.mapDoubleTap(1).to(2),
    { type: 'basic', from: raw, to: null },
  ]
  return {
    constructorFrom: new k.BasicManipulatorBuilder(raw).from,
    constructorBare: one(new k.BasicManipulatorBuilder(raw)),
    constructorTo: one(new k.BasicManipulatorBuilder(raw).to(custom).to('b', '⌘', { lazy: true })),
    rawFrom: one(k.map(raw).to([{ key_code: 36 }, custom])),
    rawAny: one(k.map({ any: 'consumer_key_code' }).toFromEvent()),
    rawSimultaneous: one(
      k.map({ simultaneous: [{ consumer_key_code: 9 }, { pointing_button: 3 }] }),
    ),
    key: one(k.map('/', '⌘⌥', '⌃').to(1)),
    sideKey: one(k.map('r⌘').to('‹⌥')),
    optionalOnly: one(k.map(1, '', '⌘').to(2)),
    optionalAliases: ['optionalAny', '?any', '??', '?⌘⌥', '?‹⌘⌥', '?r⇧', { optional: '⌘⌥' }].map(
      (mods) => one(k.map(1, mods).to(2)),
    ),
    consumer: one(k.mapConsumerKey('menu', '⌘⌥', '⌃').to('spacebar')),
    button: one(k.mapPointingButton('button2', '??').toPointingButton('button3')),
    emptyTo: one(k.map('a').to([]).toIfAlone([]).toIfHeldDown([]).toAfterKeyUp([])),
    modifierActions: one(k.map('a').toHyper().toMeh({ repeat: false }).toSuperHyper().toNone()),
    codeActions: one(
      k
        .map('b')
        .toConsumerKey('rewind')
        .toConsumerKey('mute', '⌘', { lazy: true })
        .toGenericDesktop(129, '⇧', { repeat: false })
        .toPointingButton('button3', '⌘', { lazy: true }),
    ),
    shellActions: one(
      k
        .map('c')
        .to$('date')
        .toApp('System Settings.app')
        .toPaste('Hello')
        .toInputSource({ language: 'en' }),
    ),
    variableActions: one(
      k
        .map('d')
        .toVar('layer')
        .toVar('held', true, false, 'set')
        .toVarExpression('count', { expression: 'count + 1', key_up_expression: 'count - 1' })
        .toUnsetVar('count')
        .toNotificationMessage('id', 'text')
        .toRemoveNotificationMessage('id'),
    ),
    mouseActions: one(
      k
        .map('e')
        .toMouseKey({ x: 100, y: -20 })
        .toStickyModifier('fn')
        .toCgEventDoubleClick(2)
        .toMouseCursorPosition({
          x: '30%',
          y: 0,
          relative_to: 'current_position',
          fallback_to: 'window',
        }),
    ),
    softwareActions: one(
      k
        .map('f')
        .toSleepSystem()
        .toSleepSystem(100)
        .toSendUserCommand({ cmd: 'open', args: [1, false] }, '/tmp/sock')
        .toFromEvent(),
    ),
    sequence: one(
      k
        .map('g')
        .toTypeSequence('A! ', { ' ': k.toKey('spacebar') })
        .to('⏎'),
    ),
    timing: one(
      k
        .map('h')
        .to('a')
        .toIfAlone(custom)
        .toIfAlone(2, '⌘', { lazy: true })
        .toIfHeldDown('c', '⌃', { repeat: false })
        .toIfHeldDown([k.toKey(3), custom])
        .toAfterKeyUp('d', '⇧', { halt: true })
        .toAfterKeyUp(k.toUnsetVar('held'))
        .toDelayedAction([k.toKey('a')], k.toKey('b'))
        .toDelayedAction(custom, [k.toKey('d')])
        .description('old')
        .description('timing')
        .condition(k.ifVar('x'))
        .condition(k.ifVar('y').build())
        .parameters({
          'basic.simultaneous_threshold_milliseconds': 1,
          'basic.to_if_alone_timeout_milliseconds': 2,
        })
        .parameters({ 'basic.simultaneous_threshold_milliseconds': 3 }),
    ),
    otherPressed: one(
      k
        .map('a')
        .toIfOtherKeyPressed(
          [{ key_code: 'tab', modifiers: { optional: ['any'] } }, { consumer_key_code: 'menu' }],
          [k.toKey('left_command'), custom],
        )
        .toIfOtherKeyPressed([{ key_code: 'escape' }], 'b', '⌘', { lazy: true }),
    ),
    otherSingle: one(k.map('a').toIfOtherKeyPressed([{ pointing_button: 'button4' }], custom)),
    chord: one(
      k
        .mapSimultaneous(['a', '←', 2, { any: 'pointing_button' }], chordOptions, 123)
        .modifiers('⌘', '⌥')
        .to('escape')
        .parameters({ 'basic.to_if_alone_timeout_milliseconds': 200 }),
    ),
    chordBare: one(k.mapSimultaneous([1, 2]).modifiers(null)),
    chordZero: one(k.mapSimultaneous([1, 2], {}, 0).modifiers('?›⌘')),
    chordOverride: one(
      k
        .mapSimultaneous(['a', 's'], undefined, 60)
        .parameters({ 'basic.simultaneous_threshold_milliseconds': 85 }),
    ),
    scrollBare: one(k.mouseMotionToScroll()),
    scrollEmptyModifiers: one(k.mouseMotionToScroll().modifiers(null)),
    scroll: one(
      k
        .mouseMotionToScroll()
        .modifiers('›⌘⌥', '⌃')
        .condition(k.ifVar('a'))
        .condition(k.ifVar('b'))
        .options({ speed_multiplier: 1, momentum_scroll_enabled: false })
        .options({ speed_multiplier: 2 }),
    ),
    scrollOptional: one(k.mouseMotionToScroll().modifiers('?›⌥')),
    defaults: k.defaultDoubleTapParameters,
    doubleTap: k.mapDoubleTap(1).to(2).build(),
    doubleModifier: k.mapDoubleTap('left_shift').to(1).build(),
    doubleDisabled: k.mapDoubleTap('fn').singleTap(null).delay(11).to(2).build(),
    doubleRemap: k.mapDoubleTap('left_shift').singleTap(k.toKey(0)).to(1).build(),
    doubleSticky: k
      .mapDoubleTap('a', '⌘', 22)
      .to(2)
      .singleTap(k.toKey('fn', undefined, { lazy: false }))
      .toIfHeldDown(5)
      .build(),
    doubleModifiers: k.mapDoubleTap('/', '‹⌘⌥', '›⌃⇧', 33).to('a').build(),
    doubleAny: k.mapDoubleTap('a', 'any').to('⇥').build(),
    doubleOptional: k.mapDoubleTap(1, 'optionalAny', 44).to(2).build(),
    doubleOptionalSide: k.mapDoubleTap(1, '?>⌘').to(2).build(),
    doubleConditions: k
      .mapDoubleTap('⇪', null, '⌘')
      .to(2)
      .description('tap')
      .condition(k.ifVar('active'))
      .toDelayedAction(custom, [])
      .toAfterKeyUp(3)
      .parameters({ 'basic.to_delayed_action_delay_milliseconds': 345 })
      .build(),
    doubleContext: k.complexModifications([k.rule('context').manipulators(contextual)], context)
      .rules[0].manipulators,
    normalize: k
      .rule('input')
      .manipulators([rawBasic, keyMap, k.map('z').to('x'), k.mapDoubleTap('b').to('a')])
      .build().manipulators,
    simpleEmpty: k.simpleModifications([]),
    simple: k.simpleModifications([
      k.map(1).to(2),
      keyMap,
      rawBasic,
      k.mapPointingButton('button4').to([]),
    ]),
    rejectSimple: invalidSimple.map((m) => rejects(() => k.simpleModifications([m]))),
    rejectFrom: [
      () => k.map('‹⌘⌥'),
      () => k.map('‹x'),
      () => k.map(1, '?⌘⌥x'),
      () => k.map('vk_none'),
      () => k.mapSimultaneous(['']),
      () => k.mapSimultaneous(['vk_none']),
      () => k.mapDoubleTap('vk_none'),
      () => k.mapDoubleTap('f21'),
    ].map(rejects),
  }
}
