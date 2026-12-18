const rejected = (fn) => {
  try {
    fn()
    return false
  } catch {
    return true
  }
}

module.exports = (k) => {
  const options = {
    lazy: true,
    repeat: false,
    hold_down_milliseconds: 200,
    halt: false,
    conditions: [{ type: 'variable_if', name: 'enabled', value: true }],
  }
  return {
    keys: ['slash', '/', 0, 9, 'r', 'r⌘', '↖︎', '␣', 'vk_none'].map((key) => k.toKey(key)),
    modifiedKeys: [
      k.toKey('slash', '⌘', options),
      k.toKey(1, '⌘⌥'),
      k.toKey(1, { left: '⌘', right: '⌥' }),
      k.toKey(1, ['‹⌘', '›⌥']),
      k.toKey(1, '›⌘⇧'),
      k.toKey('a', undefined, { modifiers: ['fn'] }),
      k.toKey('b', [], { modifiers: ['fn'] }),
      k.toKey('c', {}, { repeat: false }),
    ],
    invalidKeys: ['f24', 'copy', 'menu', 'qwerty', 'l⌘⌥'].map((key) =>
      rejected(() => k.toKey(key)),
    ),
    shortcuts: [k.toHyper(), k.toMeh(), k.toSuperHyper(), k.toNone()],
    shortcutOptions: [
      k.toHyper(options),
      k.toMeh(options),
      k.toSuperHyper(options),
      k.toNone(options),
    ],
    consumer: [...k.fromAndToConsumerKeyCodes, ...k.toOnlyConsumerKeyCodes].map((code) =>
      k.toConsumerKey(code),
    ),
    buttons: k.pointingButtons.map((button) => k.toPointingButton(button)),
    desktop: k.toGenericDesktop(129),
    modifiedEvents: [
      k.toConsumerKey('play_or_pause', 'Hyper', options),
      k.toGenericDesktop(130, 'l⌘', options),
      k.toPointingButton('button3', ['⇧', '⌥'], options),
    ],
    shell: k.to$('echo "Hello world"'),
    apps: [
      'Finder',
      'Visual Studio Code.app',
      '"Notes"',
      '"My App.app"',
      '/Applications/Xcode.app',
      'Test.app.app',
      'myapp',
    ].map(k.toApp),
    paste: k.toPaste('First line\n"Second"'),
    sounds: k.systemSounds,
    play: [...k.systemSounds, '/tmp/my sound.mp3', 'tink'].map(k.toPlaySound),
    input: k.toInputSource({ language: 'ja', input_source_id: 'a', input_mode_id: 'b' }),
    variable: [
      k.toSetVar('x'),
      k.toSetVar('x', 0),
      k.toSetVar('mode', 'normal'),
      k.toSetVar('y', true, false),
      k.toSetVar('flag', false, true, 'unset'),
      k.toSetVar('z', 1, 2, 'set'),
      k.toUnsetVar('z'),
    ],
    expression: [
      k.toSetVarExpression('count', { expression: 'count + 1' }),
      k.toSetVarExpression('test', { expression: 'x + 1', key_up_expression: 'x - 1' }),
    ],
    notification: [k.toNotificationMessage('id', 'text'), k.toRemoveNotificationMessage('id')],
    mouse: k.toMouseKey({
      x: -1,
      y: 2,
      vertical_wheel: 10,
      horizontal_wheel: -5,
      speed_multiplier: 1.5,
    }),
    sticky: [
      k.toStickyModifier('fn'),
      k.toStickyModifier('left_option', 'on'),
      k.toStickyModifier('right_control', 'off'),
    ],
    doubleClick: k.toCgEventDoubleClick(2),
    cursor: [
      k.toMouseCursorPosition({ x: 10, y: 20 }),
      k.toMouseCursorPosition({
        x: '50%',
        y: '25%',
        screen: 1,
        relative_to: 'focused_window',
        fallback_to: 'screen',
      }),
    ],
    sleep: [k.toSleepSystem(), k.toSleepSystem(0), k.toSleepSystem(300)],
    send: [
      k.toSendUserCommand('hello'),
      k.toSendUserCommand(false, ''),
      k.toSendUserCommand({ command: 'set_window_frames', ids: [1, 2] }, '/tmp/sock'),
      k.toSendUserCommand({ endpoint: 'inside', value: null }),
    ],
    replay: k.toFromEvent(),
    sequence: k.toTypeSequence('1!aA>←'),
    alphabet: k.toTypeSequence('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890'),
    punctuation: k.toTypeSequence('-=[]\\;\'`,./!@#$%^&*()"+:<>?_{|}~'),
    symbols: k.toTypeSequence('↑↓←→⇞⇟⏎⎋⌫⌦⇥␣'),
    custom: k.toTypeSequence('12 Ä\n', {
      2: k.toKey(3),
      ' ': k.toKey('spacebar'),
      Ä: k.toKey('q', '⌥'),
      '\n': k.toKey('⏎'),
    }),
    empty: k.toTypeSequence(''),
    unknown: [' ', '\n', 'x€', '⇪', '↖︎'].map((text) => rejected(() => k.toTypeSequence(text))),
  }
}
