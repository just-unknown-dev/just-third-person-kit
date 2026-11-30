// The camera's player controls: the look turns the orbit, the zoom moves it
// in and out within its limits, its look reader lives as long as the
// system is in a world, and nothing turns while time stands still. Held,
// the free look turns the camera round the character while it keeps
// running the way it was; let go, the camera swings back.
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart';
import 'package:just_third_person_kit/just_third_person_kit.dart';

const _dt = 1 / 60;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late World world;
  setUp(() {
    world = World()..initialize();
    addTearDown(world.dispose);
  });

  test("the camera's look turns the orbit; down looks down, clamped", () {
    final orbit = OrbitFollowComponent(
      yaw: 0,
      pitch: -0.3,
      minPitch: -1,
      maxPitch: 0.5,
    );
    final camera = ThirdPersonCameraComponent(sensitivity: 2);
    ThirdPersonCameraSystem.applyLook(orbit, camera, const Offset(0.1, 0.05));
    expect(orbit.yaw, closeTo(0.2, 1e-9));
    expect(orbit.pitch, closeTo(-0.4, 1e-9));
    ThirdPersonCameraSystem.applyLook(
      orbit,
      camera..invertY = true,
      const Offset(0, 0.05),
    );
    expect(orbit.pitch, closeTo(-0.3, 1e-9));
    ThirdPersonCameraSystem.applyLook(
      orbit,
      camera..invertY = false,
      const Offset(0, 10),
    );
    expect(orbit.pitch, -1);
  });

  test(
    'the zoom moves it in and out by a share of the distance a second, kept within its limits',
    () {
      final orbit = OrbitFollowComponent(
        distance: 6,
        minDistance: 2,
        maxDistance: 12,
      );
      final camera = ThirdPersonCameraComponent(zoomSpeed: 1.5);
      ThirdPersonCameraSystem.applyZoom(orbit, camera, 1, 0.5);
      expect(
        orbit.distance,
        closeTo(6 * 0.4723665527410147, 1e-9),
        reason: 'in: e^-0.75 of the way',
      );
      ThirdPersonCameraSystem.applyZoom(orbit, camera, -1, 0.5);
      expect(orbit.distance, closeTo(6, 1e-9), reason: 'out again as far');
      ThirdPersonCameraSystem.applyZoom(orbit, camera, 1, 10);
      expect(orbit.distance, 2, reason: 'no nearer than its nearest');
      ThirdPersonCameraSystem.applyZoom(orbit, camera, -1, 10);
      expect(orbit.distance, 12, reason: 'no farther than its farthest');
      ThirdPersonCameraSystem.applyZoom(orbit, camera, -1, 0);
      ThirdPersonCameraSystem.applyZoom(orbit, camera, 0, 1);
      expect(orbit.distance, 12, reason: 'no time, or no zoom: no change');
    },
  );

  test(
    'it makes its look reader when it joins a world and lets it go when it leaves',
    () {
      final input = InputService();
      addTearDown(input.dispose);
      final systems = ThirdPersonKit.systems(
        input: input,
        camera: OutputCamera(position: Offset.zero, zoom: 1),
      );
      final camera = systems.whereType<ThirdPersonCameraSystem>().single;
      expect(
        camera.look,
        isNull,
        reason: 'a list made only to look at listens to nothing',
      );

      world.addSystem(camera);
      expect(camera.look, isNotNull);
      world.removeSystem(camera);
      expect(camera.look, isNull);
    },
  );

  group('the free look', () {
    late OrbitFollowComponent orbit;
    late ThirdPersonCameraComponent camera;

    setUp(() {
      orbit = OrbitFollowComponent(
        yaw: 0.5,
        pitch: -0.3,
        minPitch: -1,
        maxPitch: 0.5,
      );
      camera = ThirdPersonCameraComponent();
    });

    void look(Offset turn, {required bool held}) =>
        ThirdPersonCameraSystem.applyFreeLook(
          orbit,
          camera,
          turn,
          held: held,
          deltaTime: _dt,
        );

    void letGoUntilBack() {
      for (var i = 0; i < 600 && camera.freeLookYaw != null; i++) {
        look(Offset.zero, held: false);
      }
    }

    test('held, the look turns the camera alone; the heading stays', () {
      look(const Offset(0.4, 0.1), held: true);
      expect(orbit.yaw, closeTo(0.9, 1e-9));
      expect(orbit.pitch, closeTo(-0.4, 1e-9));
      expect((camera.freeLookYaw, camera.freeLookPitch), (0.5, -0.3));
      look(const Offset(0.4, 0), held: true);
      expect(camera.freeLookYaw, 0.5, reason: 'kept from when it began');
    });

    test('let go, it swings back to where it faced, then forgets it', () {
      look(const Offset(1, 0.2), held: true);
      look(Offset.zero, held: false);
      expect(orbit.yaw, inExclusiveRange(0.5, 1.5), reason: 'eased, not cut');
      expect(camera.freeLookYaw, 0.5, reason: 'still on the way back');
      letGoUntilBack();
      expect(camera.freeLookYaw, isNull);
      expect(camera.freeLookPitch, isNull);
      expect(orbit.yaw, closeTo(0.5, 1e-9));
      expect(orbit.pitch, closeTo(-0.3, 1e-9));
    });

    test('the shorter way round, after looking round more than once', () {
      look(const Offset(2 * math.pi + 0.5, 0), held: true);
      var turned = 0.0;
      var last = orbit.yaw;
      while (camera.freeLookYaw != null) {
        look(Offset.zero, held: false);
        turned += (orbit.yaw - last).abs();
        last = orbit.yaw;
      }
      expect(turned, closeTo(0.5, 1e-6));
      expect(orbit.yaw, closeTo(0.5 + 2 * math.pi, 1e-9));
    });

    test('a look while it swings back steers where it swings back to', () {
      look(const Offset(1, 0), held: true);
      look(Offset.zero, held: false);
      look(const Offset(0.2, 0), held: false);
      expect(camera.freeLookYaw, closeTo(0.7, 1e-9));
      letGoUntilBack();
      expect(orbit.yaw, closeTo(0.7, 1e-9));
    });

    test('a return of 0 is back at once', () {
      camera.freeLookReturn = 0;
      look(const Offset(1, 0.2), held: true);
      look(Offset.zero, held: false);
      expect(camera.freeLookYaw, isNull);
      expect((orbit.yaw, orbit.pitch), (0.5, -0.3));
    });

    test(
      "the kit's characters run relative to where the camera faced while it looks round",
      () {
        final input = InputService()
          ..loadAsset(
            InputActionAsset.fromJson({
              'format': 'just_inputs',
              'version': 3,
              'name': 'free look',
              'maps': [
                {
                  'id': 'm1',
                  'name': 'player',
                  'actions': [
                    {
                      'id': 'a1',
                      'name': 'look',
                      'type': 'vector2',
                      'passThrough': true,
                      'bindings': [
                        {'id': 'b1', 'path': '<Mouse>/delta'},
                      ],
                    },
                    {
                      'id': 'a2',
                      'name': 'freeLook',
                      'type': 'button',
                      'bindings': [
                        {'id': 'b2', 'path': '<Keyboard>/leftAlt'},
                      ],
                    },
                  ],
                },
              ],
            }),
          );
        addTearDown(input.dispose);
        final output = OutputCamera(position: Offset.zero, zoom: 1);
        final systems = ThirdPersonKit.systems(input: input, camera: output);
        final cameras = systems.whereType<ThirdPersonCameraSystem>().single;
        final controller = systems
            .whereType<ThirdPersonControllerSystem>()
            .single;
        world.addSystem(cameras);
        addTearDown(() => world.removeSystem(cameras));
        world.createEntityWithComponents([
          orbit..yaw = 0.25,
          camera,
        ], name: 'Camera Rig');
        var now = 0.0;
        void frame({double mouse = 0}) {
          if (mouse != 0) input.mouse.injectDelta(Offset(mouse, 0));
          input.update(now += _dt);
          world.frame(_dt, 1);
        }

        frame(mouse: 100);
        expect(orbit.yaw, greaterThan(0.25));
        expect(
          controller.cameraYaw(),
          output.yaw,
          reason: 'not held: relative to the camera',
        );

        final began = orbit.yaw;
        input.handleKeyEvent(
          const KeyDownEvent(
            physicalKey: PhysicalKeyboardKey.altLeft,
            logicalKey: LogicalKeyboardKey.altLeft,
            timeStamp: Duration.zero,
          ),
        );
        frame(mouse: 100);
        expect(orbit.yaw, greaterThan(began), reason: 'the camera turns');
        expect(
          controller.cameraYaw(),
          began,
          reason: 'the run keeps the way the camera faced',
        );

        input.handleKeyEvent(
          const KeyUpEvent(
            physicalKey: PhysicalKeyboardKey.altLeft,
            logicalKey: LogicalKeyboardKey.altLeft,
            timeStamp: Duration.zero,
          ),
        );
        for (var i = 0; i < 120; i++) {
          frame();
        }
        expect(orbit.yaw, closeTo(began, 1e-9), reason: 'swung back');
        expect(cameras.heading, isNull);
        expect(controller.cameraYaw(), output.yaw);
      },
    );
  });

  test('it turns the view before the camera brain frames it', () {
    final camera = ThirdPersonCameraSystem(actions: InputService().actions);
    expect(camera.priority, greaterThan(SystemPriorities.camera));
  });

  group('the mouse look', () {
    late InputService input;
    late OrbitFollowComponent orbit;

    setUp(() {
      input = InputService()
        ..loadAsset(LookActions.addTo(InputActionAsset.empty));
      addTearDown(input.dispose);
      final system = ThirdPersonCameraSystem(actions: input.actions);
      world.addSystem(system);
      // Its look reader is let go before the input service.
      addTearDown(() => world.removeSystem(system));
      orbit = OrbitFollowComponent(yaw: 0.25, pitch: -0.3);
      world.createEntityWithComponents([
        orbit,
        ThirdPersonCameraComponent(),
      ], name: 'Camera Rig');
    });

    test('turns the orbit while time runs', () {
      input.mouse.injectDelta(const Offset(100, 0));
      world.frame(_dt, 1);
      expect(orbit.yaw, greaterThan(0.25));
    });

    test(
      'turns nothing while time stands still, and is dropped rather than kept for later',
      () {
        // An editor authoring the level, or a pause: the rig keeps the turn
        // it was given (and saved with).
        input.mouse.injectDelta(const Offset(100, 40));
        world.frame(0, 1);
        expect((orbit.yaw, orbit.pitch), (0.25, -0.3));
        world.frame(_dt, 1);
        expect(
          (orbit.yaw, orbit.pitch),
          (0.25, -0.3),
          reason: 'no jump as time moves again',
        );
      },
    );
  });
}
