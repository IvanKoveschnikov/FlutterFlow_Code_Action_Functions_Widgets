// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, unused_import

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

class FaceProofPlatform {
  FaceProofPlatform._();

  /// WEB: возвращает 5 фото: center, left, right, up, down
  /// ВАЖНО: ЛОГИКА НЕ МЕНЯЛАСЬ — только тексты вынесены в аргументы.
  static Future<List<FFUploadedFile>?> start(
    BuildContext context, {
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

    // Buttons (в твоём UI кнопок нет — но оставляем, чтобы API был общий)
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
  }) async {
    final texts = _FaceProofTexts.build(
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

    return Navigator.of(context).push<List<FFUploadedFile>?>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FaceProofWebScreen(texts: texts),
      ),
    );
  }
}

class _FaceProofTexts {
  static Map<String, String> build({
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
  }) {
    // ДЕФОЛТЫ = твои текущие строки (чтобы поведение было такое же даже без аргументов)
    final m = <String, String>{
      // Titles
      'title_preparing': 'Face proof',
      'title_center': 'Look straight',
      'title_left': 'Turn LEFT',
      'title_right': 'Turn RIGHT',
      'title_up': 'Tilt UP',
      'title_down': 'Tilt DOWN',
      'title_done': 'Done',
      'title_error': 'Error',

      // Hints / states
      'hint_preparing': 'Preparing…',
      'hint_requesting_camera': 'Requesting camera…',
      'hint_loading_model': 'Loading face model…',
      'hint_no_face': 'No face in frame',
      'hint_move_closer': 'Move closer to the camera',
      'hint_tap_to_start': 'Tap to start camera',
      'hint_done': 'Done',

      // Step texts
      'step_center':
          'Look STRAIGHT. Hold until green. BLINK, then keep eyes OPEN',
      'step_left': 'Turn LEFT. Hold green. BLINK, then keep eyes OPEN',
      'step_right': 'Turn RIGHT. Hold green. BLINK, then keep eyes OPEN',
      'step_up': 'Tilt UP. Hold green. BLINK, then keep eyes OPEN',
      'step_down': 'Tilt DOWN. Hold green. BLINK, then keep eyes OPEN',

      // Overlay
      'overlay_blink_then_hold': 'BLINK THEN HOLD OPEN',
      'overlay_move_to_target': 'MOVE TO TARGET',

      // Buttons (на будущее)
      'btn_start': 'Start',
      'btn_cancel': 'Cancel',
      'btn_take_photo': 'Take photo',
      'btn_retry': 'Retry',

      // Errors
      'err_web_elements_not_found':
          'Web elements not found (video/canvas). Please reload.',
      'err_https_required': 'Camera requires HTTPS (secure context).',
      'err_permission_denied': 'Camera permission denied',
      'err_no_camera': 'No camera found',
      'err_unknown': 'Unknown error',
    };

    void put(String key, String? v) {
      if (v == null) return;
      final s = v.trim();
      if (s.isEmpty) return;
      m[key] = s;
    }

    // Titles
    put('title_preparing', titlePreparing);
    put('title_center', titleCenter);
    put('title_left', titleLeft);
    put('title_right', titleRight);
    put('title_up', titleUp);
    put('title_down', titleDown);
    put('title_done', titleDone);
    put('title_error', titleError);

    // Hints
    put('hint_preparing', hintPreparing);
    put('hint_requesting_camera', hintRequestingCamera);
    put('hint_loading_model', hintLoadingModel);
    put('hint_no_face', hintNoFace);
    put('hint_move_closer', hintMoveCloser);
    put('hint_tap_to_start', hintTapToStart);
    put('hint_done', hintDone);

    // Steps
    put('step_center', stepCenter);
    put('step_left', stepLeft);
    put('step_right', stepRight);
    put('step_up', stepUp);
    put('step_down', stepDown);

    // Overlay
    put('overlay_blink_then_hold', overlayBlinkThenHold);
    put('overlay_move_to_target', overlayMoveToTarget);

    // Buttons
    put('btn_start', btnStart);
    put('btn_cancel', btnCancel);
    put('btn_take_photo', btnTakePhoto);
    put('btn_retry', btnRetry);

    // Errors
    put('err_web_elements_not_found', errWebElementsNotFound);
    put('err_https_required', errHttpsRequired);
    put('err_permission_denied', errPermissionDenied);
    put('err_no_camera', errNoCamera);
    put('err_unknown', errUnknown);

    return m;
  }
}

enum _Step { preparing, center, left, right, up, down, done, error }

class _FaceProofWebScreen extends StatefulWidget {
  const _FaceProofWebScreen({required this.texts});

  final Map<String, String> texts;

  @override
  State<_FaceProofWebScreen> createState() => _FaceProofWebScreenState();
}

class _FaceProofWebScreenState extends State<_FaceProofWebScreen>
    with SingleTickerProviderStateMixin {
  static int _seed = 0;

  late final String _viewType;
  StreamSubscription<html.MessageEvent>? _sub;

  _Step _step = _Step.preparing;
  late String _hint;
  String? _error;

  bool _ready = false;
  bool _waitingBlink = false;
  double _hold = 0.0;

  late final AnimationController _anim;
  late final Animation<double> _pulse;

  final List<FFUploadedFile> _captures = [];

  String _t(String key) => widget.texts[key] ?? '';

  @override
  void initState() {
    super.initState();

    _hint = _t('hint_preparing');

    _viewType =
        'face_proof_view_${DateTime.now().millisecondsSinceEpoch}_${_seed++}';

    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulse = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
    );

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final root = html.DivElement()
        ..id = '$_viewType-root'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.position = 'relative'
        ..style.overflow = 'hidden'
        ..style.background = '#000';

      final video = html.VideoElement()
        ..id = '$_viewType-video'
        ..autoplay = true
        ..muted = true
        ..setAttribute('playsinline', 'true')
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover'
        ..style.transform = 'scaleX(-1)';

      final canvas = html.CanvasElement()
        ..id = '$_viewType-canvas'
        ..style.position = 'absolute'
        ..style.left = '0'
        ..style.top = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.pointerEvents = 'none';

      root.children.add(video);
      root.children.add(canvas);

      _injectJs(
        viewType: _viewType,
        videoId: video.id!,
        canvasId: canvas.id!,
        texts: widget.texts,
      );

      return root;
    });

    _sub = html.window.onMessage.listen(_onMessage);
  }

  @override
  void dispose() {
    try {
      html.window.postMessage({
        'tag': 'face_proof',
        'viewType': _viewType,
        'type': 'dispose',
      }, '*');
    } catch (_) {}

    _sub?.cancel();
    _anim.dispose();
    super.dispose();
  }

  void _postToJs(String type, Map<String, dynamic> payload) {
    try {
      html.window.postMessage({
        'tag': 'face_proof',
        'viewType': _viewType,
        'type': type,
        ...payload,
      }, '*');
    } catch (_) {}
  }

  void _onMessage(html.MessageEvent e) {
    final data = e.data;
    if (data is! Map) return;
    if (data['tag'] != 'face_proof') return;
    if (data['viewType'] != _viewType) return;

    final type = (data['type'] ?? '').toString();

    if (type == 'state') {
      setState(() {
        _step = _parseStep((data['step'] ?? '').toString());
        _hint = (data['hint'] ?? _hint).toString();
        _waitingBlink = data['waitingBlink'] == true;
      });
      return;
    }

    if (type == 'metrics') {
      setState(() {
        _ready = data['ready'] == true;
        _hold = (data['hold'] is num)
            ? (data['hold'] as num).toDouble().clamp(0.0, 1.0)
            : 0.0;
      });
      return;
    }

    if (type == 'error') {
      setState(() {
        _error = (data['message'] ?? _t('err_unknown')).toString();
        _step = _Step.error;
      });
      return;
    }

    if (type == 'capture') {
      final label = (data['label'] ?? '').toString();
      final dataUrl = (data['dataUrl'] ?? '').toString();
      if (!dataUrl.startsWith('data:image/')) return;

      final bytes = _dataUrlToBytes(dataUrl);
      if (bytes == null || bytes.isEmpty) return;

      _captures.add(FFUploadedFile(
        name: 'face_$label.jpg',
        bytes: bytes,
      ));

      if (_captures.length >= 5) {
        Navigator.of(context).pop(_captures);
      } else {
        setState(() {});
      }
      return;
    }
  }

  _Step _parseStep(String s) {
    switch (s) {
      case 'center':
        return _Step.center;
      case 'left':
        return _Step.left;
      case 'right':
        return _Step.right;
      case 'up':
        return _Step.up;
      case 'down':
        return _Step.down;
      case 'done':
        return _Step.done;
      case 'error':
        return _Step.error;
      case 'preparing':
      default:
        return _Step.preparing;
    }
  }

  Uint8List? _dataUrlToBytes(String dataUrl) {
    try {
      final comma = dataUrl.indexOf(',');
      if (comma < 0) return null;
      return base64Decode(dataUrl.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  void _injectJs({
    required String viewType,
    required String videoId,
    required String canvasId,
    required Map<String, String> texts,
  }) {
    final script = html.ScriptElement()
      ..type = 'module'
      ..text = _jsCode(
        viewType: viewType,
        videoId: videoId,
        canvasId: canvasId,
        texts: texts,
      );
    html.document.body?.append(script);
  }

  String _jsCode({
    required String viewType,
    required String videoId,
    required String canvasId,
    required Map<String, String> texts,
  }) {
    final textsJson = jsonEncode(texts);

    return """
const VIEW_TYPE = ${jsonEncode(viewType)};
const VIDEO_ID = ${jsonEncode(videoId)};
const CANVAS_ID = ${jsonEncode(canvasId)};
const TEXTS = ${textsJson};

function T(key, fallback){
  try{
    const v = TEXTS && TEXTS[key];
    if (typeof v === 'string' && v.trim().length) return v;
  }catch(e){}
  return fallback || '';
}

const VISION_BUNDLE_URL = 'https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.20/vision_bundle.mjs';
const WASM_BASE = 'https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.20/wasm';
const MODEL_URL = 'https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/1/face_landmarker.task';

// Blink->capture tuning:
const CAPTURE_DELAY_MS = 450;      // после моргания подождать
const OPEN_FRAMES_NEEDED = 3;      // сколько кадров глаза должны быть открыты
const PENDING_TIMEOUT_MS = 2000;   // если не удалось захватить - сбросить

let stopped = false;
let stream = null;
let landmarker = null;

let step = 'preparing';
let waitingBlink = false;

let baseline = null;
let hold = 0;
let lastT = 0;
let stableFrames = 0;

let prevClosed = false;
let lastCloseT = 0;

let captured = 0;

// pending capture after blink
let pending = null; // {label, atMs, startMs}
let openFrames = 0;

let onResize = null;
let onMsg = null;

function post(type, payload) {
  try {
    window.postMessage(Object.assign({ tag:'face_proof', viewType: VIEW_TYPE, type }, payload || {}), '*');
  } catch (e) {}
}
function setState(s, hint) {
  step = s;
  post('state', { step: s, hint, waitingBlink });
}
function setMetrics(ready, hold01) {
  post('metrics', { ready: !!ready, hold: Math.max(0, Math.min(1, hold01 || 0)), captured });
}

function clamp(x,a,b){ return Math.max(a, Math.min(b, x)); }
function sleep(ms){ return new Promise(r=>setTimeout(r, ms)); }
function mirrorX(x){ return 1 - x; }

function isIOS(){
  const ua = navigator.userAgent || '';
  return /iPhone|iPad|iPod/i.test(ua);
}

async function waitForEl(id, tries=60, delay=50){
  for (let i=0;i<tries;i++){
    const el = document.getElementById(id);
    if (el) return el;
    await sleep(delay);
  }
  return null;
}

function normalizedTurn(lm){
  const nose = lm[1];
  const lc = lm[234];
  const rc = lm[454];

  const noseX = mirrorX(nose.x);
  const lcX = mirrorX(lc.x);
  const rcX = mirrorX(rc.x);

  const faceW = Math.abs(rcX - lcX);
  const mid = (lcX + rcX)/2;
  const shift = noseX - mid;
  const turn = faceW > 1e-6 ? (shift / faceW) : 0;
  return { turn, faceW };
}

function ratioUpDown(lm){
  const nose = lm[1];
  const chin = lm[152];
  const forehead = lm[10];
  const eyeMidY = (lm[159].y + lm[386].y) / 2;

  const faceH = Math.abs(chin.y - forehead.y) + 1e-6;
  const noseEye = (nose.y - eyeMidY) / faceH;
  return { noseEye, faceH };
}

function eulerFromMatrix(m){
  const r00 = m[0], r01 = m[4], r02 = m[8];
  const r10 = m[1], r11 = m[5], r12 = m[9];
  const r20 = m[2], r21 = m[6], r22 = m[10];

  const sy = Math.sqrt(r00*r00 + r10*r10);

  let x, y, z;
  if (sy > 1e-6) {
    x = Math.atan2(r21, r22);
    y = Math.atan2(-r20, sy);
    z = Math.atan2(r10, r00);
  } else {
    x = Math.atan2(-r12, r11);
    y = Math.atan2(-r20, sy);
    z = 0;
  }
  const toDeg = (rad)=>rad*180/Math.PI;
  return { pitchDeg: toDeg(x), yawDeg: toDeg(y), rollDeg: toDeg(z) };
}

function blinkValue(result){
  if (result.faceBlendshapes && result.faceBlendshapes.length) {
    const cats = result.faceBlendshapes[0].categories || [];
    const l = cats.find(c=>c.categoryName==='eyeBlinkLeft');
    const r = cats.find(c=>c.categoryName==='eyeBlinkRight');
    if (l || r) {
      const v = ((l?l.score:0)+(r?r.score:0))/2;
      return { mode:'blend', v };
    }
  }
  try {
    const lm = result.faceLandmarks[0];
    const lU = lm[159], lD = lm[145], lO = lm[33], lI = lm[133];
    const rU = lm[386], rD = lm[374], rO = lm[362], rI = lm[263];
    const lVert = Math.abs(lU.y - lD.y);
    const lHor = Math.abs(lO.x - lI.x) + 1e-6;
    const rVert = Math.abs(rU.y - rD.y);
    const rHor = Math.abs(rO.x - rI.x) + 1e-6;
    const ear = ((lVert/lHor)+(rVert/rHor))/2;
    return { mode:'ear', v: ear };
  } catch(e) {
    return { mode:'none', v: 0 };
  }
}

function isBlinkClosed(b){
  if (b.mode==='blend') return b.v > 0.60;
  if (b.mode==='ear') return b.v < 0.18;
  return false;
}

function drawOverlay(canvas, ready, step, hold01, waitingBlink){
  const ctx = canvas.getContext('2d');
  const w = canvas.width, h = canvas.height;
  ctx.clearRect(0,0,w,h);

  ctx.save();
  ctx.strokeStyle = ready ? 'rgba(80,255,140,0.95)' : 'rgba(255,255,255,0.75)';
  ctx.lineWidth = ready ? 4 : 3;
  ctx.beginPath();
  ctx.ellipse(w/2, h*0.58, w*0.28, h*0.34, 0, 0, Math.PI*2);
  ctx.stroke();
  ctx.restore();

  ctx.save();
  ctx.globalAlpha = 0.9;
  ctx.fillStyle = ready ? 'rgba(80,255,140,0.95)' : 'rgba(255,255,255,0.65)';
  const size = Math.max(26, Math.min(46, w*0.06));
  const cy = h*0.58;
  let cx = w*0.5;

  if (step==='left') cx = w*0.28;
  if (step==='right') cx = w*0.72;

  ctx.beginPath();
  if (step==='left') {
    ctx.moveTo(cx - size*0.6, cy);
    ctx.lineTo(cx + size*0.35, cy - size*0.45);
    ctx.lineTo(cx + size*0.35, cy + size*0.45);
  } else if (step==='right') {
    ctx.moveTo(cx + size*0.6, cy);
    ctx.lineTo(cx - size*0.35, cy - size*0.45);
    ctx.lineTo(cx - size*0.35, cy + size*0.45);
  } else if (step==='up') {
    ctx.moveTo(cx, cy - size*0.65);
    ctx.lineTo(cx - size*0.45, cy + size*0.25);
    ctx.lineTo(cx + size*0.45, cy + size*0.25);
  } else if (step==='down') {
    ctx.moveTo(cx, cy + size*0.65);
    ctx.lineTo(cx - size*0.45, cy - size*0.25);
    ctx.lineTo(cx + size*0.45, cy - size*0.25);
  } else {
    ctx.moveTo(cx - size*0.45, cy);
    ctx.lineTo(cx, cy - size*0.35);
    ctx.lineTo(cx + size*0.45, cy);
    ctx.lineTo(cx, cy + size*0.35);
  }
  ctx.closePath();
  ctx.fill();
  ctx.restore();

  const barW = w*0.44;
  const barH = Math.max(8, Math.min(12, h*0.012));
  const bx = (w-barW)/2;
  const by = h*0.86;

  ctx.save();
  ctx.fillStyle = 'rgba(0,0,0,0.35)';
  ctx.fillRect(bx, by, barW, barH);
  ctx.fillStyle = ready ? 'rgba(80,255,140,0.95)' : 'rgba(255,255,255,0.65)';
  ctx.fillRect(bx, by, barW*clamp(hold01,0,1), barH);
  ctx.restore();

  ctx.save();
  ctx.font = 'bold 14px system-ui, -apple-system, Segoe UI';
  ctx.fillStyle = waitingBlink ? 'rgba(80,255,140,0.95)' : 'rgba(255,255,255,0.65)';
  const msg = waitingBlink
    ? T('overlay_blink_then_hold','BLINK THEN HOLD OPEN')
    : T('overlay_move_to_target','MOVE TO TARGET');
  ctx.fillText(msg, bx, by - 10);
  ctx.restore();
}

function captureJpeg(video){
  const targetW = 480;
  const vw = video.videoWidth || 1280;
  const vh = video.videoHeight || 720;
  const scale = targetW / vw;
  const targetH = Math.round(vh * scale);

  const c = document.createElement('canvas');
  c.width = targetW;
  c.height = targetH;

  const ctx = c.getContext('2d');
  ctx.drawImage(video, 0, 0, targetW, targetH);

  return c.toDataURL('image/jpeg', 0.75);
}

function nextStep(){
  if (step==='center') return 'left';
  if (step==='left') return 'right';
  if (step==='right') return 'up';
  if (step==='up') return 'down';
  if (step==='down') return 'done';
  return 'done';
}

function hintForStep(s){
  if (s==='center') return T('step_center','Look STRAIGHT. Hold until green. BLINK, then keep eyes OPEN');
  if (s==='left') return T('step_left','Turn LEFT. Hold green. BLINK, then keep eyes OPEN');
  if (s==='right') return T('step_right','Turn RIGHT. Hold green. BLINK, then keep eyes OPEN');
  if (s==='up') return T('step_up','Tilt UP. Hold green. BLINK, then keep eyes OPEN');
  if (s==='down') return T('step_down','Tilt DOWN. Hold green. BLINK, then keep eyes OPEN');
  return T('hint_done','Done');
}

function stepTargetOk(turn, pitchDeg, rollDeg, ratio){
  const rollOk = Math.abs(rollDeg) < 18;
  if (!baseline) return { ok:false };

  const dTurn = turn - baseline.turn;
  const dPitch = pitchDeg - baseline.pitchDeg;
  const dRatio = ratio - baseline.ratio;

  const TURN_TH = 0.16;
  const CENTER_TURN = 0.08;
  const PITCH_TH = 12;
  const CENTER_PITCH = 10;
  const RATIO_TH = 0.045;

  if (!rollOk) return { ok:false };

  if (step==='center') {
    const ok = Math.abs(dTurn) < CENTER_TURN && Math.abs(dPitch) < CENTER_PITCH;
    return { ok };
  }
  if (step==='left') {
    const ok = dTurn <= -TURN_TH && Math.abs(dPitch) < 18;
    return { ok };
  }
  if (step==='right') {
    const ok = dTurn >= TURN_TH && Math.abs(dPitch) < 18;
    return { ok };
  }
  if (step==='up') {
    const ok = (dPitch <= -PITCH_TH) || (dRatio <= -RATIO_TH);
    return { ok };
  }
  if (step==='down') {
    const ok = (dPitch >= PITCH_TH) || (dRatio >= RATIO_TH);
    return { ok };
  }
  return { ok:false };
}

function cleanup(video){
  try { stopped = true; } catch(e){}
  try {
    if (stream) stream.getTracks().forEach(t=>t.stop());
  } catch(e){}
  try {
    if (video) {
      video.pause();
      video.srcObject = null;
    }
  } catch(e){}
  try { if (landmarker) landmarker.close(); } catch(e){}
  try { landmarker = null; } catch(e){}
  try { stream = null; } catch(e){}

  try {
    if (onResize) window.removeEventListener('resize', onResize);
  } catch(e){}
  try {
    if (onMsg) window.removeEventListener('message', onMsg);
  } catch(e){}
}

async function requestCamera(video){
  setState('preparing', T('hint_requesting_camera','Requesting camera…'));

  let lastErr = null;
  for (let i=0;i<4;i++){
    try{
      stream = await navigator.mediaDevices.getUserMedia({
        video: {
          facingMode: 'user',
          width: { ideal: 1280 },
          height: { ideal: 720 },
        },
        audio: false,
      });
      lastErr = null;
      break;
    }catch(e){
      lastErr = e;
      await sleep(250 + i*250);
    }
  }
  if (lastErr) throw lastErr;

  // IMPORTANT: video must exist here
  if (!video) throw new Error(T('err_web_elements_not_found','Web elements not found'));

  video.srcObject = stream;

  let played = false;
  for (let i=0;i<4;i++){
    try{
      await video.play();
      played = true;
      break;
    }catch(e){
      await sleep(250);
    }
  }
  if (!played) {
    setState('preparing', T('hint_tap_to_start','Tap to start camera'));
  }

  await new Promise((res)=> {
    if (video.readyState >= 2) return res(true);
    video.onloadedmetadata = ()=>res(true);
  });
}

async function loadModel(){
  setState('preparing', T('hint_loading_model','Loading face model…'));

  const mod = await import(VISION_BUNDLE_URL);
  const FaceLandmarker = mod.FaceLandmarker;
  const FilesetResolver = mod.FilesetResolver;

  const fileset = await FilesetResolver.forVisionTasks(WASM_BASE);

  landmarker = await FaceLandmarker.createFromOptions(fileset, {
    baseOptions: { modelAssetPath: MODEL_URL },
    runningMode: 'VIDEO',
    numFaces: 1,
    outputFaceBlendshapes: true,
    outputFacialTransformationMatrixes: true,
  });
}

function resetSession(){
  captured = 0;
  baseline = null;
  hold = 0;
  lastT = 0;
  stableFrames = 0;
  prevClosed = false;
  lastCloseT = 0;
  pending = null;
  openFrames = 0;

  step = 'center';
  waitingBlink = false;
  setState('center', hintForStep('center'));
  setMetrics(false, 0);
}

async function startPipeline(){
  const video = await waitForEl(VIDEO_ID, 80, 50);
  const canvas = await waitForEl(CANVAS_ID, 80, 50);

  if (!video || !canvas) {
    post('error', { message: T('err_web_elements_not_found','Web elements not found (video/canvas). Please reload.') });
    return;
  }

  function syncCanvas(){
    const rect = video.getBoundingClientRect();
    canvas.width = Math.max(1, Math.floor(rect.width * devicePixelRatio));
    canvas.height = Math.max(1, Math.floor(rect.height * devicePixelRatio));
  }

  onResize = () => syncCanvas();
  window.addEventListener('resize', onResize);
  syncCanvas();

  await requestCamera(video);
  await loadModel();
  resetSession();

  function loop(){
    if (stopped) return;

    try{
      const rect = video.getBoundingClientRect();
      const needW = Math.floor(rect.width * devicePixelRatio);
      const needH = Math.floor(rect.height * devicePixelRatio);
      if (canvas.width !== needW || canvas.height !== needH) {
        canvas.width = Math.max(1, needW);
        canvas.height = Math.max(1, needH);
      }

      const now = performance.now();
      const dt = lastT ? (now - lastT) : 16;
      lastT = now;

      if (video.readyState < 2) {
        drawOverlay(canvas, false, step, 0, false);
        requestAnimationFrame(loop);
        return;
      }

      const res = landmarker.detectForVideo(video, now);

      if (!res || !res.faceLandmarks || !res.faceLandmarks.length) {
        hold = Math.max(0, hold - dt/500);
        stableFrames = 0;
        waitingBlink = false;
        pending = null;
        openFrames = 0;

        setMetrics(false, hold);
        setState(step, T('hint_no_face','No face in frame'));
        drawOverlay(canvas, false, step, hold, false);
        requestAnimationFrame(loop);
        return;
      }

      const lm = res.faceLandmarks[0];
      const nt = normalizedTurn(lm);
      const ud = ratioUpDown(lm);

      let pitchDeg = 0, rollDeg = 0;
      if (res.facialTransformationMatrixes && res.facialTransformationMatrixes.length) {
        const m = res.facialTransformationMatrixes[0].data;
        const eul = eulerFromMatrix(m);
        pitchDeg = eul.pitchDeg;
        rollDeg = eul.rollDeg;
      }

      if (nt.faceW < 0.18) {
        hold = Math.max(0, hold - dt/500);
        stableFrames = 0;
        waitingBlink = false;
        pending = null;
        openFrames = 0;

        setMetrics(false, hold);
        setState(step, T('hint_move_closer','Move closer to the camera'));
        drawOverlay(canvas, false, step, hold, false);
        requestAnimationFrame(loop);
        return;
      }

      // baseline
      if (!baseline && step==='center') {
        const okCenter = Math.abs(nt.turn) < 0.06;
        if (okCenter) {
          stableFrames++;
          if (stableFrames > 8) {
            baseline = { turn: nt.turn, pitchDeg, ratio: ud.noseEye };
            stableFrames = 0;
          }
        } else {
          stableFrames = 0;
        }
      }

      let targetOk = false;
      if (baseline) {
        const chk = stepTargetOk(nt.turn, pitchDeg, rollDeg, ud.noseEye);
        targetOk = chk.ok;
      }

      // hold
      if (targetOk) {
        hold = Math.min(1, hold + dt/450);
      } else {
        hold = Math.max(0, hold - dt/350);
        waitingBlink = false;
        pending = null;
        openFrames = 0;
      }

      if (hold >= 1) waitingBlink = true;

      // blink detection
      const b = blinkValue(res);
      const closed = isBlinkClosed(b);

      if (!closed) openFrames++; else openFrames = 0;

      let blinkEvent = false;
      if (waitingBlink) {
        if (closed && !prevClosed) {
          lastCloseT = now;
        }
        if (!closed && prevClosed) {
          const dur = now - lastCloseT;
          if (dur > 40 && dur < 900) blinkEvent = true;
        }
      }
      prevClosed = closed;

      // schedule capture AFTER blink
      if (waitingBlink && hold>=1 && blinkEvent && !pending) {
        pending = {
          label: step,
          atMs: now + CAPTURE_DELAY_MS,
          startMs: now
        };
        // сбросим openFrames, чтобы точно дождаться открытых глаз
        openFrames = 0;
      }

      // pending logic: wait delay + eyes open N frames
      if (pending) {
        const tooLong = (now - pending.startMs) > PENDING_TIMEOUT_MS;
        if (tooLong) {
          pending = null;
          openFrames = 0;
        } else {
          const canCapture =
            (now >= pending.atMs) &&
            (!closed) &&
            (openFrames >= OPEN_FRAMES_NEEDED) &&
            (hold >= 1) &&
            targetOk;

          if (canCapture) {
            const label = pending.label;
            const dataUrl = captureJpeg(video);
            captured++;
            post('capture', { label, dataUrl });

            pending = null;
            openFrames = 0;

            const ns = nextStep();
            if (ns === 'done') {
              setState('done', T('hint_done','Done'));
              setMetrics(true, 1);
            } else {
              step = ns;
              hold = 0;
              waitingBlink = false;
              setState(step, hintForStep(step));
              setMetrics(false, 0);
            }
          }
        }
      }

      drawOverlay(canvas, hold>=1, step, hold, waitingBlink);

      setMetrics(hold>=1, hold);
      requestAnimationFrame(loop);
    }catch(err){
      post('error', { message: (err && err.message) ? err.message : String(err) });
    }
  }

  requestAnimationFrame(loop);

  // dispose handler
  onMsg = (ev) => {
    const d = ev.data;
    if (!d || d.tag!=='face_proof' || d.viewType!==VIEW_TYPE) return;

    if (d.type==='dispose') {
      cleanup(video);
      return;
    }

    if (d.type==='tapStart') {
      // на iOS/если autoplay был заблокирован
      try { video.play(); } catch(e){}
    }
  };
  window.addEventListener('message', onMsg);
}

async function main(){
  try{
    if (!window.isSecureContext) {
      post('error', { message: T('err_https_required','Camera requires HTTPS (secure context).') });
      return;
    }

    // iOS: безопаснее всегда начинать с "Tap"
    if (isIOS()) {
      setState('preparing', T('hint_tap_to_start','Tap to start camera'));
      // запускаем pipeline, но камера стартанёт после user gesture play()
      await startPipeline();
      return;
    }

    // desktop: авто
    await startPipeline();
  }catch(e){
    post('error', { message: (e && e.message) ? e.message : String(e) });
  }
}

main();
""";
  }

  String _titleForStep(_Step s) {
    switch (s) {
      case _Step.center:
        return _t('title_center');
      case _Step.left:
        return _t('title_left');
      case _Step.right:
        return _t('title_right');
      case _Step.up:
        return _t('title_up');
      case _Step.down:
        return _t('title_down');
      case _Step.done:
        return _t('title_done');
      case _Step.error:
        return _t('title_error');
      case _Step.preparing:
      default:
        return _t('title_preparing');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: HtmlElementView(viewType: _viewType)),

          // Tap-to-start (важно для iOS Safari)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _postToJs('tapStart', {}),
              child: const SizedBox.shrink(),
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            top: pad.top + 12,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(null),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _titleForStep(_step),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.18),
                    ),
                  ),
                  child: Text(
                    '\${_captures.length}/5',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            top: pad.top + 58,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _hint,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: _hold,
                          backgroundColor: Colors.white.withOpacity(0.12),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _ready
                                ? const Color(0xFF50FF8C)
                                : Colors.white.withOpacity(0.55),
                          ),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ScaleTransition(
                        scale: _pulse,
                        child: Icon(
                          _waitingBlink ? Icons.remove_red_eye : Icons.face,
                          color: _waitingBlink
                              ? const Color(0xFF50FF8C)
                              : Colors.white.withOpacity(0.85),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Colors.redAccent.withOpacity(0.95),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
