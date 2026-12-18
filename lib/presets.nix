{ k, lib }:
let
  event = v: if builtins.isAttrs v then v else k.toKey v;
  halt = v: event v // { halt = true; };
  pairs = [
    [
      0
      1
    ]
    [
      0
      2
    ]
    [
      0
      3
    ]
    [
      1
      2
    ]
    [
      1
      3
    ]
    [
      2
      3
    ]
  ];
in
{
  tapHold =
    {
      from,
      tap ? from,
      hold ? null,
      haltOnCancel ? false,
      threshold ? null,
      ...
    }@args:
    k.map (
      removeAttrs args [
        "tap"
        "hold"
        "haltOnCancel"
        "threshold"
      ]
      // {
        toIfAlone = halt tap;
        toDelayedAction = {
          invoked = k.toNone { };
          canceled = if haltOnCancel then halt tap else event tap;
        };
      }
      // lib.optionalAttrs (hold != null) { toIfHeldDown = halt hold; }
      // lib.optionalAttrs (threshold != null) {
        parameters = (args.parameters or { }) // {
          "basic.to_if_held_down_threshold_milliseconds" = threshold;
        };
      }
    );

  # Each hand runs pinky to index. Match the longest chord first, then both
  # orders of each pair so fast consecutive taps retain their typing order.
  homeRowMods =
    {
      left ? [
        "a"
        "s"
        "d"
        "f"
      ],
      right ? [
        ";"
        "l"
        "k"
        "j"
      ],
      modifiers ? [
        "control"
        "option"
        "command"
        "shift"
      ],
      triples ? [
        [
          0
          1
          2
        ]
        [
          0
          1
          3
        ]
        [
          0
          2
          3
        ]
        [
          1
          2
          3
        ]
      ],
      haltOnCancel ? [ ],
    }:
    let
      hand =
        side: keys:
        let
          at = builtins.elemAt keys;
          mod = i: "${side}_${builtins.elemAt modifiers i}";
          chord =
            indices:
            let
              selected = map at indices;
              pair = builtins.length selected == 2;
            in
            k.mapSimultaneous (
              {
                keys =
                  if side == "right" && builtins.length indices == 4 then lib.reverseList selected else selected;
                toIfHeldDown = k.toKey {
                  key = mod (builtins.head indices);
                  modifiers = map mod (builtins.tail indices);
                };
              }
              // lib.optionalAttrs pair {
                options.key_down_order = "strict";
                toIfAlone = selected;
              }
            );
          single =
            i: from:
            k.tapHold {
              inherit from;
              hold = mod i;
              haltOnCancel = builtins.elem from haltOnCancel;
            };
        in
        map chord (
          [
            [
              0
              1
              2
              3
            ]
          ]
          ++ triples
          ++ lib.concatMap (p: [
            p
            (lib.reverseList p)
          ]) pairs
        )
        ++ lib.imap0 single keys;
    in
    if
      !(builtins.all (xs: builtins.length xs == 4) [
        left
        right
        modifiers
      ])
      || builtins.length (lib.unique (left ++ right)) != 8
    then
      throw "homeRowMods requires four modifiers and four distinct keys on each hand"
    else
      hand "left" left ++ hand "right" right;
}
