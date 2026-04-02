// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Platform-specific import (НЕ МЕНЯЕМ ИМЕНА ФАЙЛОВ)
import '/custom_code/face_proof_platform_io.dart'
    if (dart.library.html) '/custom_code/face_proof_platform_web.dart';

Future<List<FFUploadedFile>?> startFaceProof3Photos(
  BuildContext context,
  // Titles
  String? titlePreparing,
  String? titleCenter,
  String? titleLeft,
  String? titleRight,
  String? titleUp,
  String? titleDown,
  String? titleDone,
  String? titleError,

  // Hints / states
  String? hintPreparing,
  String? hintRequestingCamera,
  String? hintLoadingModel,
  String? hintNoFace,
  String? hintMoveCloser,
  String? hintTapToStart,
  String? hintDone,

  // Step texts
  String? stepCenter,
  String? stepLeft,
  String? stepRight,
  String? stepUp,
  String? stepDown,

  // Overlay labels
  String? overlayBlinkThenHold,
  String? overlayMoveToTarget,

  // Buttons
  String? btnStart,
  String? btnCancel,
  String? btnTakePhoto,
  String? btnRetry,

  // Errors
  String? errWebElementsNotFound,
  String? errHttpsRequired,
  String? errPermissionDenied,
  String? errNoCamera,
  String? errUnknown,
) async {
  /// MODIFY CODE ONLY BELOW THIS LINE

  return await FaceProofPlatform.start(
    context,
    titlePreparing: titlePreparing,
    titleCenter: titleCenter,
    titleLeft: titleLeft,
    titleRight: titleRight,
    titleUp: titleUp,
    titleDown: titleDown,
    titleDone: titleDone,
    titleError: titleError,
    hintPreparing: hintPreparing,
    hintRequestingCamera: hintRequestingCamera,
    hintLoadingModel: hintLoadingModel,
    hintNoFace: hintNoFace,
    hintMoveCloser: hintMoveCloser,
    hintTapToStart: hintTapToStart,
    hintDone: hintDone,
    stepCenter: stepCenter,
    stepLeft: stepLeft,
    stepRight: stepRight,
    stepUp: stepUp,
    stepDown: stepDown,
    overlayBlinkThenHold: overlayBlinkThenHold,
    overlayMoveToTarget: overlayMoveToTarget,
    btnStart: btnStart,
    btnCancel: btnCancel,
    btnTakePhoto: btnTakePhoto,
    btnRetry: btnRetry,
    errWebElementsNotFound: errWebElementsNotFound,
    errHttpsRequired: errHttpsRequired,
    errPermissionDenied: errPermissionDenied,
    errNoCamera: errNoCamera,
    errUnknown: errUnknown,
  );

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
