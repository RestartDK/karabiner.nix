module.exports = (k) => {
  const binding = () => k.map('h').to('←')
  const bind = (layer) => layer.manipulators([binding()])
  const condition = () => k.ifVar('ready').unless()
  const app = () => k.ifApp('app')
  const custom = () => new k.ConditionBuilder({ type: 'variable_if', name: 'custom', value: true })
  const rejects = (make, pattern) => {
    try {
      make().build()
    } catch (error) {
      if (!pattern.test(error.message)) throw error
      return true
    }
    return false
  }
  return {
    defaults: [k.defaultLayerParameters, k.defaultDuoLayerParameters, k.defaultSimlayerParameters],
    emptyLayer: k.layer('a', '').build(),
    multipleKeys: k
      .layer(['⇪', 4, '␣'])
      .manipulators({ 1: k.toKey(2) })
      .build(),
    conditions: k
      .layer('a', 'mode', 2, -1)
      .condition(custom(), condition())
      .manipulators([binding().condition(k.ifEventChanged())])
      .build(),
    notification: k.layer('a').description('Navigate').notification().build(),
    blankDescription: [
      k.layer('a').description('').notification().delay().build(),
      bind(k.layer('b').description('').leaderMode().delay().notification()).build(),
      k.duoLayer('c', 'd').description('').notification().build(),
    ],
    hyper: bind(k.hyperLayer('a', 'hyper', 'on', 'off')).build(),
    modifier: k
      .modifierLayer('‹⌘', 'b')
      .manipulators([
        k.map('f', {}).to('q'),
        k.map('g', 'any', '⇧').to('r'),
        k.map('i', '??').to('s'),
        k.mouseMotionToScroll().modifiers('⌥'),
      ])
      .build(),
    optionalModifier: bind(k.layer('c').modifiers('', '›⌥')).build(),
    optionalAny: k
      .layer('d')
      .modifiers('??')
      .manipulators([
        binding(),
        k.map(1, 'r⌘').to(2),
        k.map(3, 'any').to(4),
        k.map(5, '⇧', 'any').to(6),
      ])
      .build(),
    configure: k
      .layer('⇪')
      .configKey(
        (m) =>
          m
            .to('b')
            .toIfAlone('c', '⌘')
            .toIfHeldDown('d')
            .toAfterKeyUp('e')
            .toDelayedAction(k.toKey('f'), k.toKey('g')),
        true,
      )
      .build(),
    replaceAll: k
      .layer('x')
      .configKey((m) => m.toIfAlone('x', '⌥'), true)
      .build(),
    leader: k
      .layer('a')
      .leaderMode()
      .notification()
      .manipulators([
        k.map(1).to(2),
        k.map(3),
        k.mouseMotionToScroll(),
        k.mapDoubleTap(4).to(5).singleTap(k.toKey(6)),
      ])
      .build(),
    sticky: bind(
      k
        .layer('b')
        .modifiers('??')
        .condition(app())
        .notification('Stay')
        .leaderMode({ sticky: true, escape: ['␣', { pointing_button: 'button2' }] }),
    ).build(),
    noEscape: bind(k.layer('c').leaderMode({ escape: [] })).build(),
    delay: k.layer('a').delay().notification().build(),
    delayedLeader: bind(
      k
        .hyperLayer('d', 'slow', true, false)
        .delay(125)
        .notification('Slow')
        .leaderMode({ escape: '⇪' })
        .configKey((m) => m.toIfHeldDown('h').toDelayedAction(k.toKey('g'), k.toKey('f'))),
    ).build(),
    shared: k.complexModifications([
      bind(k.layer('a', 'one').notification()),
      k.rule('plain').manipulators([binding()]),
      bind(k.layer(['a', 'b'], 'two', 2, -2).configKey((m) => m.to('k').toAfterKeyUp('l'))),
      bind(k.layer('a', 'one').configKey((m) => m.toIfAlone('q'), true)),
      bind(k.layer('a', 'three').condition(condition(), app())),
      bind(k.layer('a', 'four').condition(app(), condition())),
      bind(k.layer('a', 'five').modifiers('??')),
      bind(k.simlayer('x', 'six').enableLayer('a', 'b')),
      bind(k.simlayer('y', 'seven').modifiers(null).enableLayer('a')),
    ]),
    sharedLeader: k.complexModifications([
      bind(k.layer('a', 'first').leaderMode()),
      bind(k.layer('a', 'second').leaderMode()),
      bind(
        k
          .layer('a', 'third')
          .leaderMode()
          .configKey((m) => m.toAfterKeyUp('f')),
      ),
      bind(k.layer('a', 'fourth')),
      bind(k.layer('a', 'last').leaderMode()),
    ]),
    duplicateKeys: k.complexModifications([
      bind(k.layer(['a', 'b', 'a']).configKey((m) => m.to('x'))),
      bind(k.layer('b', 'other')),
    ]),
    sharedDelay: k.complexModifications([
      bind(
        k
          .layer('a', 'one')
          .delay()
          .configKey((m) => m.toDelayedAction(k.toKey('d'), [])),
      ),
      bind(k.layer('a', 'two').configKey((m) => m.toDelayedAction(k.toKey('e'), k.toKey('f')))),
    ]),
    duo: bind(k.duoLayer(1, 2)).build(),
    duoAliases: k.duoLayer('⇪', '␣').notification().build(),
    duoOptions: k
      .duoLayer('a', 'b', 'duo', 2, -1)
      .description('Two')
      .threshold(150)
      .options({ key_up_order: 'strict_inverse', to_after_key_up: [k.toKey('x')] })
      .condition(condition(), custom())
      .toIfActivated(k.toKey('y'))
      .toIfActivated(k.toSetVar('extra'))
      .toIfDeactivated(k.toKey('z'))
      .notification()
      .build(),
    duoLeader: bind(
      k.duoLayer('a', 'b').leaderMode().notification('Two').toIfDeactivated(k.toKey('c')),
    ).build(),
    duoSticky: bind(
      k
        .duoLayer('a', 'b')
        .options({ to_after_key_up: [k.toKey('c')] })
        .leaderMode({
          sticky: true,
          escape: { key_code: 'q', modifiers: { mandatory: ['command'] } },
        }),
    ).build(),
    duoDelay: k
      .duoLayer('x', 'y')
      .delay()
      .notification('Hold')
      .options({ key_down_order: 'insensitive' })
      .build(),
    duoDelayedLeader: bind(
      k
        .duoLayer('k', 'j')
        .delay(160)
        .threshold(80)
        .toIfActivated(k.toKey(1))
        .leaderMode({ escape: '⇪' })
        .notification(),
    ).build(),
    duoSharing: k.complexModifications([
      bind(k.duoLayer('a', 'b', 'first')),
      bind(k.duoLayer('b', 'a', 'first')),
      bind(k.duoLayer('b', 'a', 'second').delay().notification()),
      bind(k.duoLayer('a', 'b', 'third').condition(app(), condition())),
      bind(k.duoLayer('b', 'a', 'last').condition(condition(), app())),
    ]),
    duoDelayedSharing: k.complexModifications([
      bind(k.duoLayer('a', 'b', 'first').delay()),
      bind(k.duoLayer('b', 'a', 'second')),
      bind(k.duoLayer('b', 'a', 'first')),
    ]),
    sim: k
      .simlayer('b', 'mode', 95, true, false)
      .manipulators([binding(), k.map('j')])
      .build(),
    simKeys: k
      .simlayer(['⇪', 'a', 2])
      .condition(custom())
      .enableLayer('␣', 'b')
      .manipulators([binding().condition(condition()), k.map('c', 'r⌘').to('d')])
      .build(),
    simOptions: bind(
      k
        .simlayer('a')
        .description('New')
        .modifiers('›⌘', '⇧')
        .options({
          key_up_when: 'all',
          detect_key_down_uninterruptedly: false,
          to_after_key_up: [k.toKey('x')],
        })
        .toIfActivated(k.toKey('y'))
        .toIfActivated(k.toSetVar('test'))
        .toIfDeactivated(k.toKey('z')),
    ).build(),
    simNoModifiers: k
      .simlayer('a')
      .modifiers(null)
      .enableLayer('z')
      .manipulators([k.map('c', '⌥').to('d')])
      .build(),
    simExplicitOptional: k
      .simlayer('a')
      .modifiers({ optional: '⇪' })
      .manipulators([k.map('c', '⌥').to('d')])
      .build(),
    simDoubleTap: k
      .simlayer('a')
      .manipulators([k.mapDoubleTap('c').to('d')])
      .build(),
    globalParameters: k.complexModifications(
      [
        k.layer('a').manipulators([k.mapDoubleTap('x').to('y')]),
        k.layer('b').delay(false),
        k.layer('c').delay(0),
        k.layer('d').delay(90),
        bind(k.simlayer('e').enableLayer('f')),
        bind(k.simlayer('g', 'sim', 75)),
        k.duoLayer('h', 'i'),
        k.duoLayer('j', 'k').notification(false).delay(false).threshold(110),
        k.duoLayer('l', 'm').notification(true).delay(80),
      ],
      {
        'double_tap.delay_milliseconds': 131,
        'layer.delay_by_default': true,
        'layer.delay_milliseconds': 115,
        'simlayer.threshold_milliseconds': 101,
        'duo_layer.threshold_milliseconds': 102,
        'duo_layer.notification': 'Default',
        'duo_layer.delay_by_default': true,
        'duo_layer.delay_milliseconds': 103,
      },
    ),
    invalidLayerKey: rejects(() => k.layer('left_shift'), /layer key/),
    invalidSimKey: rejects(() => bind(k.simlayer('f21')), /simlayer key/),
    invalidSharedKey: rejects(() => bind(k.simlayer('a').enableLayer('vk_none')), /layer key/),
    conflictingModifiers: rejects(
      () =>
        k
          .layer('a')
          .modifiers('⌘')
          .manipulators([k.map(1, '⌥')]),
      /modifiers/,
    ),
    conflictingOptional: rejects(
      () => k.hyperLayer('a').manipulators([k.map(1, '?⌥')]),
      /modifiers/,
    ),
    conflictingSimKey: rejects(
      () => bind(k.simlayer('⇪').enableLayer('caps_lock')),
      /already used/,
    ),
    repeatedSharedKey: rejects(
      () => bind(k.simlayer('a').enableLayer('b', 'c', 'b')),
      /shared layer key/,
    ),
    emptySim: rejects(() => k.simlayer('a'), /empty/),
    unsupportedSimMember: rejects(
      () => k.simlayer('a').manipulators([k.mouseMotionToScroll()]),
      /type/,
    ),
    missingSimKey: rejects(
      () => k.simlayer('a').manipulators([k.mapConsumerKey('mute')]),
      /key_code/,
    ),
  }
}
