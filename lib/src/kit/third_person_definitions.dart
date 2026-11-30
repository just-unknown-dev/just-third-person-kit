import 'package:flutter/material.dart' show IconData, Icons;
import 'package:flutter/painting.dart';
import 'package:just_game_engine/just_game_engine.dart';

import '../camera/camera.dart';
import '../character/character.dart';
import '../level/level.dart';

/// How the kit's components are saved, loaded and shown: all 3-D, in the
/// group "Third Person".
abstract final class ThirdPersonDefinitions {
  static const String _group = 'Third Person';
  static const Color _accent = Color(0xFF7E57C2);

  /// Every one.
  static List<ComponentDefinition> get all => [
    controller,
    combat,
    camera,
    pickup,
    movingPlatform,
    checkpoint,
    killZone,
  ];

  static ComponentHints _hints(
    String name,
    String description,
    IconData icon,
    Map<String, FieldHint> fields,
  ) => ComponentHints(
    dimensions: Dimensions.threeD,
    name: name,
    group: _group,
    description: description,
    icon: icon,
    accentColor: _accent,
    fields: fields,
  );

  static FieldHint _num(
    String label,
    String suffix, {
    double step = 0.1,
    int digits = 2,
    String? description,
  }) => FieldHint(
    label: label,
    description: description,
    scrub: ScrubHint(step: step, fractionDigits: digits, suffix: suffix),
  );

  /// [ThirdPersonControllerComponent].
  static ComponentDefinition<ThirdPersonControllerComponent>
  get controller => ComponentDefinition<ThirdPersonControllerComponent>(
    type: 'ThirdPersonControllerComponent',
    id: 'third_person_controller_3d_8c51a0d2',
    create: ThirdPersonControllerComponent.new,
    hints: _hints(
      'Third Person Controller',
      'Moves a character from its input, relative to where the camera looks: walk, sprint, crouch (ducking its body), jump (with coyote time and an optional wind-up), turning to face the way it runs.',
      Icons.directions_run,
      {
        'walkSpeed': _num('Walk', 'm/s'),
        'sprintSpeed': _num('Sprint', 'm/s'),
        'crouchSpeed': _num('Crouch', 'm/s'),
        'crouchHeight': _num(
          'Crouch height',
          'm',
          description:
              "Its body's height while crouching; it stands again only where there is room.",
        ),
        'acceleration': _num('Accel.', 'm/s²', step: 1, digits: 0),
        'airAcceleration': _num('Air accel.', 'm/s²', step: 1, digits: 0),
        'jumpSpeed': _num('Jump', 'm/s'),
        'jumpDelay': _num(
          'Wind-up',
          's',
          step: 0.01,
          description:
              'How long a jump crouches before it leaves the ground: 0 leaves at once.',
        ),
        'coyoteTime': _num(
          'Coyote',
          's',
          step: 0.01,
          description: 'How long after an edge a jump still works.',
        ),
        'jumpBuffer': _num(
          'Buffer',
          's',
          step: 0.01,
          description: 'How long a jump pressed early is remembered.',
        ),
        'turnSpeed': _num('Turn', 'rad/s', step: 0.5, digits: 1),
        'facingOffset': _num(
          'Facing',
          'rad',
          description: 'Added to the way it faces: π for a glTF character.',
        ),
        'fallLimit': _num(
          'Fall limit',
          'm',
          step: 1,
          digits: 0,
          description:
              'How far it may fall below the lowest of its spawn points (where it started, or the lowest checkpoint reached) before it is put back.',
        ),
      },
    ),
    fields: [
      _decimal<ThirdPersonControllerComponent>(
        'walkSpeed',
        (c) => c.walkSpeed,
        (c, v) => c.walkSpeed = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'sprintSpeed',
        (c) => c.sprintSpeed,
        (c, v) => c.sprintSpeed = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'crouchSpeed',
        (c) => c.crouchSpeed,
        (c, v) => c.crouchSpeed = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'crouchHeight',
        (c) => c.crouchHeight,
        (c, v) => c.crouchHeight = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'acceleration',
        (c) => c.acceleration,
        (c, v) => c.acceleration = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'airAcceleration',
        (c) => c.airAcceleration,
        (c, v) => c.airAcceleration = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'jumpSpeed',
        (c) => c.jumpSpeed,
        (c, v) => c.jumpSpeed = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'jumpDelay',
        (c) => c.jumpDelay,
        (c, v) => c.jumpDelay = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'coyoteTime',
        (c) => c.coyoteTime,
        (c, v) => c.coyoteTime = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'jumpBuffer',
        (c) => c.jumpBuffer,
        (c, v) => c.jumpBuffer = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'turnSpeed',
        (c) => c.turnSpeed,
        (c, v) => c.turnSpeed = v,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'facingOffset',
        (c) => c.facingOffset,
        (c, v) => c.facingOffset = v,
        min: null,
      ),
      _decimal<ThirdPersonControllerComponent>(
        'fallLimit',
        (c) => c.fallLimit,
        (c, v) => c.fallLimit = v,
      ),
      _action<ThirdPersonControllerComponent>(
        'moveAction',
        (c) => c.moveAction,
        (c, v) => c.moveAction = v,
      ),
      _action<ThirdPersonControllerComponent>(
        'jumpAction',
        (c) => c.jumpAction,
        (c, v) => c.jumpAction = v,
      ),
      _action<ThirdPersonControllerComponent>(
        'sprintAction',
        (c) => c.sprintAction,
        (c, v) => c.sprintAction = v,
      ),
      _action<ThirdPersonControllerComponent>(
        'crouchAction',
        (c) => c.crouchAction,
        (c, v) => c.crouchAction = v,
      ),
    ],
  );

  /// [ThirdPersonCombatComponent].
  static ComponentDefinition<ThirdPersonCombatComponent>
  get combat => ComponentDefinition<ThirdPersonCombatComponent>(
    type: 'ThirdPersonCombatComponent',
    id: 'third_person_combat_3d_d41e7c25',
    create: ThirdPersonCombatComponent.new,
    hints: _hints(
      'Third Person Combat',
      'Punch and kick chains from a combo set: a press in a strike\'s combo window chains the next; each blow lands at its hit time.',
      Icons.sports_mma,
      {
        'combosPath': const FieldHint(
          label: 'Combos',
          fileExtensions: ['combos.json', 'json'],
        ),
        'guardTime': _num(
          'Guard',
          's',
          description:
              'How long it keeps its guard after a strike, standing still.',
        ),
      },
    ),
    fields: [
      FieldDefinition(
        name: 'combosPath',
        kind: FieldTypes.assetRef,
        read: (c) => (c as ThirdPersonCombatComponent).combosPath,
        write: (c, v) =>
            (c as ThirdPersonCombatComponent).combosPath = v as String,
      ),
      _action<ThirdPersonCombatComponent>(
        'punchAction',
        (c) => c.punchAction,
        (c, v) => c.punchAction = v,
      ),
      _action<ThirdPersonCombatComponent>(
        'kickAction',
        (c) => c.kickAction,
        (c, v) => c.kickAction = v,
      ),
      _text<ThirdPersonCombatComponent>(
        'punchChain',
        (c) => c.punchChain,
        (c, v) => c.punchChain = v,
      ),
      _text<ThirdPersonCombatComponent>(
        'kickChain',
        (c) => c.kickChain,
        (c, v) => c.kickChain = v,
      ),
      _decimal<ThirdPersonCombatComponent>(
        'guardTime',
        (c) => c.guardTime,
        (c, v) => c.guardTime = v,
      ),
    ],
  );

  /// [ThirdPersonCameraComponent].
  static ComponentDefinition<ThirdPersonCameraComponent>
  get camera => ComponentDefinition<ThirdPersonCameraComponent>(
    type: 'ThirdPersonCameraComponent',
    id: 'third_person_camera_3d_4e2f9b17',
    create: ThirdPersonCameraComponent.new,
    hints: _hints(
      'Third Person Camera',
      "The player's turn and zoom for an orbit-follow camera: the look actions turn it, the zoom axis moves it in and out.",
      Icons.threesixty,
      {
        'sensitivity': _num('Sensitivity', '×'),
        'invertY': const FieldHint(label: 'Invert Y'),
        'zoomSpeed': _num('Zoom', '/s'),
        'freeLookAction': const FieldHint(
          label: 'Free look',
          description:
              'Held, the look turns the camera round the character without '
              'turning the way it runs.',
        ),
        'freeLookReturn': _num(
          'Free look return',
          's',
          step: 0.05,
          description:
              'Seconds the camera takes to swing back once the free look '
              'is let go; 0 is at once.',
        ),
      },
    ),
    fields: [
      _decimal<ThirdPersonCameraComponent>(
        'sensitivity',
        (c) => c.sensitivity,
        (c, v) => c.sensitivity = v,
      ),
      _bool<ThirdPersonCameraComponent>(
        'invertY',
        (c) => c.invertY,
        (c, v) => c.invertY = v,
      ),
      _decimal<ThirdPersonCameraComponent>(
        'zoomSpeed',
        (c) => c.zoomSpeed,
        (c, v) => c.zoomSpeed = v,
      ),
      _action<ThirdPersonCameraComponent>(
        'zoomAction',
        (c) => c.zoomAction,
        (c, v) => c.zoomAction = v,
      ),
      _action<ThirdPersonCameraComponent>(
        'freeLookAction',
        (c) => c.freeLookAction,
        (c, v) => c.freeLookAction = v,
      ),
      _decimal<ThirdPersonCameraComponent>(
        'freeLookReturn',
        (c) => c.freeLookReturn,
        (c, v) => c.freeLookReturn = v,
      ),
    ],
  );

  /// [Pickup3DComponent].
  static ComponentDefinition<Pickup3DComponent>
  get pickup => ComponentDefinition<Pickup3DComponent>(
    type: 'Pickup3DComponent',
    id: 'pickup_3d_b7d03c45',
    create: Pickup3DComponent.new,
    hints: _hints(
      'Pickup 3D',
      'Taken by a player who touches it (give it a sensor collider), counting its value. Spins and bobs.',
      Icons.star_outline,
      {
        'value': const FieldHint(label: 'Value'),
        'spinSpeed': _num('Spin', 'rad/s'),
        'bobHeight': _num('Bob', 'm', step: 0.01),
        'bobSpeed': _num('Bob speed', 'rad/s'),
      },
    ),
    fields: [
      FieldDefinition(
        name: 'value',
        kind: FieldTypes.integer,
        read: (c) => (c as Pickup3DComponent).value,
        write: (c, v) => (c as Pickup3DComponent).value = (v as num).toInt(),
      ),
      _decimal<Pickup3DComponent>(
        'spinSpeed',
        (c) => c.spinSpeed,
        (c, v) => c.spinSpeed = v,
        min: null,
      ),
      _decimal<Pickup3DComponent>(
        'bobHeight',
        (c) => c.bobHeight,
        (c, v) => c.bobHeight = v,
      ),
      _decimal<Pickup3DComponent>(
        'bobSpeed',
        (c) => c.bobSpeed,
        (c, v) => c.bobSpeed = v,
        min: null,
      ),
    ],
  );

  /// [MovingPlatform3DComponent].
  static ComponentDefinition<MovingPlatform3DComponent>
  get movingPlatform => ComponentDefinition<MovingPlatform3DComponent>(
    type: 'MovingPlatform3DComponent',
    id: 'moving_platform_3d_2a9e61f8',
    create: MovingPlatform3DComponent.new,
    hints: _hints(
      'Moving Platform 3D',
      'Goes to its travel and back (give it a kinematic body); what stands on it rides along.',
      Icons.swap_horiz,
      {
        'travel': const FieldHint(
          label: 'Travel',
          description:
              'Where it goes, from where it starts (metres; -Y is up).',
        ),
        'speed': _num('Speed', 'm/s'),
        'wait': _num('Rest', 's'),
      },
    ),
    fields: [
      FieldDefinition(
        name: 'travel',
        kind: FieldTypes.vector3,
        read: (c) => (c as MovingPlatform3DComponent).travel,
        write: (c, v) => (c as MovingPlatform3DComponent).travel = Vector3.copy(
          v as Vector3,
        ),
      ),
      _decimal<MovingPlatform3DComponent>(
        'speed',
        (c) => c.speed,
        (c, v) => c.speed = v,
      ),
      _decimal<MovingPlatform3DComponent>(
        'wait',
        (c) => c.wait,
        (c, v) => c.wait = v,
      ),
    ],
  );

  /// [Checkpoint3DComponent].
  static ComponentDefinition<Checkpoint3DComponent>
  get checkpoint => ComponentDefinition<Checkpoint3DComponent>(
    type: 'Checkpoint3DComponent',
    id: 'checkpoint_3d_6f1c8e93',
    create: Checkpoint3DComponent.new,
    hints: _hints(
      'Checkpoint 3D',
      'Reached by a player (give it a sensor collider), it is where the player comes back after a fall.',
      Icons.flag_outlined,
      {
        'order': const FieldHint(
          label: 'Order',
          description:
              'An earlier one reached later does not move the spawn back.',
        ),
      },
    ),
    fields: [
      FieldDefinition(
        name: 'order',
        kind: FieldTypes.integer,
        read: (c) => (c as Checkpoint3DComponent).order,
        write: (c, v) =>
            (c as Checkpoint3DComponent).order = (v as num).toInt(),
      ),
    ],
  );

  /// [KillZone3DComponent].
  static ComponentDefinition<KillZone3DComponent>
  get killZone => ComponentDefinition<KillZone3DComponent>(
    type: 'KillZone3DComponent',
    id: 'kill_zone_3d_93d4b2a6',
    create: KillZone3DComponent.new,
    hints: _hints(
      'Kill Zone 3D',
      'A player touching it (give it a sensor collider) is sent back to its spawn point.',
      Icons.dangerous_outlined,
      const {},
    ),
    fields: const [],
  );

  /// A number field, never below [min] — 0 unless said: a negative speed,
  /// time or turn rate makes no sense here (a negative turn speed spun the
  /// hero forever). Null for none (an angle, a spin's direction).
  static FieldDefinition _decimal<T extends Component>(
    String name,
    double Function(T c) read,
    void Function(T c, double v) write, {
    double? min = 0,
  }) => FieldDefinition(
    name: name,
    kind: FieldTypes.decimal,
    read: (c) => read(c as T),
    write: (c, v) => write(c as T, (v as num).toDouble()),
    min: min,
  );

  static FieldDefinition _bool<T extends Component>(
    String name,
    bool Function(T c) read,
    void Function(T c, bool v) write,
  ) => FieldDefinition(
    name: name,
    kind: FieldTypes.boolean,
    read: (c) => read(c as T),
    write: (c, v) => write(c as T, v as bool),
  );

  /// An input action's name: the editor offers the project's actions, and
  /// the Input Actions editor finds the field when one is renamed.
  static FieldDefinition _action<T extends Component>(
    String name,
    String Function(T c) read,
    void Function(T c, String v) write,
  ) => FieldDefinition(
    name: name,
    kind: InputDefinitions.actionType,
    read: (c) => read(c as T),
    write: (c, v) => write(c as T, v as String),
  );

  static FieldDefinition _text<T extends Component>(
    String name,
    String Function(T c) read,
    void Function(T c, String v) write,
  ) => FieldDefinition(
    name: name,
    kind: FieldTypes.text,
    read: (c) => read(c as T),
    write: (c, v) => write(c as T, v as String),
  );
}
