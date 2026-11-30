import 'package:just_game_engine/just_game_engine.dart';

/// A third-person camera's player controls: on a virtual camera with an
/// `OrbitFollowComponent`, turned by the look actions (`look`, the mouse or
/// a drag; `lookStick`, a stick) and zoomed by the `zoom` axis.
///
/// Held, the `freeLook` button looks round the character without turning
/// the way it runs; let go, the camera swings back to where it faced.
class ThirdPersonCameraComponent extends Component {
  /// Camera controls.
  ThirdPersonCameraComponent({
    this.sensitivity = 1,
    this.invertY = false,
    this.zoomSpeed = 1.5,
    this.zoomAction = 'zoom',
    this.freeLookAction = 'freeLook',
    this.freeLookReturn = 0.25,
  });

  /// Scales the look settings' turn: 2 turns twice as far.
  double sensitivity;

  /// Whether moving up looks down.
  bool invertY;

  /// How fast `zoom` moves it in and out, as a share of the distance a
  /// second at full deflection.
  double zoomSpeed;

  /// The axis action that zooms (positive moves in).
  String zoomAction;

  /// The button action that, held, turns the camera round the character
  /// without turning the way it runs. One the input asset does not have
  /// is never held: the camera always turns the way it runs.
  String freeLookAction;

  /// Seconds the camera takes to swing back to where it faced once the
  /// free look is let go (99% of the way); 0 is at once.
  double freeLookReturn;

  /// While looking round freely, and until the camera is back: the yaw it
  /// faced when the free look began, which the character runs relative to
  /// meanwhile. A look made while it swings back turns this too. Null
  /// otherwise. Run time, not saved.
  double? freeLookYaw;

  /// The pitch it swings back to with [freeLookYaw]. Run time, not saved.
  double? freeLookPitch;
}
