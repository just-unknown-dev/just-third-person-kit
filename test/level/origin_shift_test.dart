// The kit's level pieces through a shift of the world's origin: a moving
// platform goes on between its ends, moved with the world; a pickup bobs
// where it was put, not back at its old place; a fall puts the hero back at
// its spawn, and from the fall height, moved with the world.
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart';
import 'package:just_game_engine/just_game_engine_3d.dart';
import 'package:just_third_person_kit/just_third_person_kit.dart';

const _dt = 1 / 60;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late World world;
  setUp(() {
    world = World()..initialize();
    addTearDown(world.dispose);
  });

  void run(int frames) {
    for (var i = 0; i < frames; i++) {
      world.update(_dt);
    }
  }

  test('a moving platform goes on between its ends, moved with the world', () {
    world.addSystem(MovingPlatform3DSystem());
    final lift = world.createEntityWithComponents([
      TransformComponent(position: Vector3(1, 0, 0)),
      MovingPlatform3DComponent(travel: Vector3(4, 0, 0), speed: 2, wait: 0.5),
    ]);
    double x() => lift.getComponent<TransformComponent>()!.position.x;
    run(30);
    expect(x(), closeTo(2, 1e-6));
    world.floatingOrigin.shift(Vector3(2048, 0, 0));
    run(90);
    expect(x(), closeTo(5 - 2048, 1e-6), reason: 'at its far end, resting');
    run(30 + 120);
    expect(x(), closeTo(1 - 2048, 0.05), reason: 'back at its start');
  });

  test('a pickup bobs where it was put, not back at its old place', () {
    world.addSystem(Pickup3DSystem());
    final coin = world.createEntityWithComponents([
      TransformComponent(position: Vector3(3, -1, 3)),
      Pickup3DComponent(),
    ]);
    run(10);
    world.floatingOrigin.shift(Vector3(2048, 0, -1024));
    run(10);
    final p = coin.getComponent<TransformComponent>()!.position;
    expect(p.x, closeTo(3 - 2048, 1e-9));
    expect(p.z, closeTo(3 + 1024, 1e-9));
    expect(p.y, closeTo(-1, 0.5), reason: 'bobbing about its place');
  });

  test('a fall puts the hero back at its spawn, from the fall height, moved with the world', () {
    world.addSystem(Respawn3DSystem());
    final hero = world.createEntityWithComponents([
      TransformComponent(position: Vector3(0, 0, 0)),
      ThirdPersonControllerComponent(fallLimit: 10)..spawnPoint = Vector3.zero(),
      CharacterBody3DComponent(),
    ], name: 'Hero');
    final respawned = <PlayerRespawn3DEvent>[];
    world.events.on<PlayerRespawn3DEvent>(respawned.add);
    run(1);
    // shifted up as well as along: a game that lets the origin shift in
    // height (FloatingOrigin.vertical)
    world.floatingOrigin.shift(Vector3(2048, 64, 0));
    run(1);
    expect(respawned, isEmpty, reason: 'still standing where it was');
    final at = hero.getComponent<TransformComponent>()!.position..setValues(-2045, -50, 1);
    run(1);
    expect(respawned, hasLength(1), reason: '14 m down from its spawn: past the 10 m limit');
    expect([at.x, at.y, at.z], [-2048, -64, 0]);
  });
}
