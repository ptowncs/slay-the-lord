// The game exposes eight logical actions. The seven-button handheld uses the D-pad plus A, B and START.
// SELECT remains an optional keyboard/gamepad shortcut; the map is also reachable through START > MAP.
// The rest of the game only asks whether an action such as UP or A is down, regardless of its input source.

const BUTTONS = ["up", "down", "left", "right", "a", "b", "start", "select"];
const BUTTON_NAME = { up: "UP", down: "DOWN", left: "LEFT", right: "RIGHT", a: "A", b: "B", start: "START", select: "SELECT" };

// what a fresh install answers to: a keyboard, and any pad reporting the standard layout
const DEFAULT_KEYS = {
  up: ["ArrowUp", "w", "W"], down: ["ArrowDown", "s", "S"], left: ["ArrowLeft", "a", "A"], right: ["ArrowRight", "d", "D"],
  a: ["z", "Z", " "], b: ["x", "X", "Backspace", "Escape", "Shift"], start: ["Enter"], select: ["Tab", "c", "C"],
};
const DEFAULT_PADS = {
  up: [12], down: [13], left: [14], right: [15],
  a: [0, 2], b: [1, 3], start: [9], select: [8],
};

// The Pi launcher adds ?pi=1. In kiosk mode, accept the on-screen controls
// and any attached keyboard, but do not treat arbitrary screen taps or pads
// as game input.
const query = new URLSearchParams(location.search);
const isPiKiosk = query.get("pi") === "1";

const Input = {
  keys: {}, pads: {},                       // button -> [key names] / [pad button indices]
  down: new Set(),                          // buttons held this instant
  edge: new Set(),                          // buttons that went down since the last step
  padWas: new Set(),                        // for working out a pad's own edges, which it does not report
  capture: null,                            // set while the controls screen waits for a button
  padName: "",

  load() {
    this.keys = JSON.parse(JSON.stringify(DEFAULT_KEYS));
    this.pads = JSON.parse(JSON.stringify(DEFAULT_PADS));
    try {
      const s = JSON.parse(localStorage.getItem("ellyendor-binds") || "null");
      if (s && s.keys && s.pads) for (const b of BUTTONS) {
        if (Array.isArray(s.keys[b])) this.keys[b] = s.keys[b];
        if (Array.isArray(s.pads[b])) this.pads[b] = s.pads[b];
      }
    } catch (e) {}
  },
  save() { try { localStorage.setItem("ellyendor-binds", JSON.stringify({ keys: this.keys, pads: this.pads })); } catch (e) {} },
  reset() {
    this.keys = JSON.parse(JSON.stringify(DEFAULT_KEYS));
    this.pads = JSON.parse(JSON.stringify(DEFAULT_PADS));
    this.save();
  },

  forKey(name) { for (const b of BUTTONS) if (this.keys[b].includes(name)) return b; return null; },
  forPad(i) { for (const b of BUTTONS) if (this.pads[b].includes(i)) return b; return null; },

  // bind a button to one physical input, taking it off whatever else held it
  bind(button, src) {
    const table = src.kind === "pad" ? this.pads : this.keys, val = src.kind === "pad" ? src.index : src.key;
    for (const b of BUTTONS) table[b] = table[b].filter(v => v !== val);
    table[button] = [val];
    this.save();
  },

  press(b, source = "other") {
    if (!b) return;
    this.edge.add(b); this.down.add(b); Sound.init();
    window.__INPUT_DIAG__ = { button: BUTTON_NAME[b] || b, source };
  },
  release(b) { if (b) this.down.delete(b); },

  // what the controls screen shows for a row
  label(b) {
    const k = this.keys[b][0], p = this.pads[b][0];
    const kn = k === undefined ? "--" : k === " " ? "SPACE" : k.length === 1 ? k.toUpperCase() : k.replace("Arrow", "").toUpperCase();
    return p === undefined ? kn : kn + " / PAD " + p;
  },

  // ------------------------------------------------------------ gamepads
  pad() {
    const list = navigator.getGamepads ? navigator.getGamepads() : [];
    for (const g of list) if (g && g.connected) return g;
    return null;
  },

  // A pad reports levels, not events, so its edges are worked out here, once a step.
  poll() {
    if (isPiKiosk) {
      // Clear any previously-held pad buttons before ignoring gamepads.
      for (const b of BUTTONS) {
        if (this.pads[b].some(i => this.padWas.has(i))) this.release(b);
      }
      this.padWas.clear();
      this.padName = "";
      return;
    }
    const g = this.pad();
    this.padName = g ? g.id : "";
    const now = new Set();
    if (g) {
      g.buttons.forEach((btn, i) => { if (btn && (btn.pressed || btn.value > 0.5)) now.add(i); });
      // a stick or a dpad wired to an axis counts as the matching direction
      const ax = g.axes || [];
      if (ax[0] < -0.5) now.add(14); if (ax[0] > 0.5) now.add(15);
      if (ax[1] < -0.5) now.add(12); if (ax[1] > 0.5) now.add(13);
      if (ax[9] !== undefined && ax[9] > -2) {                 // the hat some cheap pads report as one axis
        const h = Math.round((ax[9] + 1) * 3.5);
        if (h === 0 || h === 1 || h === 7) now.add(12);
        if (h === 3 || h === 4 || h === 5) now.add(13);
        if (h === 5 || h === 6 || h === 7) now.add(14);
        if (h === 1 || h === 2 || h === 3) now.add(15);
      }
    }
    for (const i of now) if (!this.padWas.has(i)) {
      if (this.capture) { this.capture({ kind: "pad", index: i }); this.capture = null; }
      else this.press(this.forPad(i), "pad");
    }
    for (const b of BUTTONS) {
      const held = this.pads[b].some(i => now.has(i));
      const wasHeld = this.pads[b].some(i => this.padWas.has(i));
      if (!held && wasHeld) this.release(b);
    }
    this.padWas = now;
  },

  // ------------------------------------------------------------ the step boundary
  // hands the step its edges and clears them for the next one
  take() { const e = this.edge; this.edge = new Set(); return e; },
};

Input.load();

// ---------------------------------------------------------------- keyboard
addEventListener("keydown", e => {
  if (Input.capture && !e.repeat) { e.preventDefault(); Input.capture({ kind: "key", key: e.key }); Input.capture = null; return; }
  const b = Input.forKey(e.key);
  if (!b) return;
  e.preventDefault();
  if (!e.repeat) Input.press(b, "keyboard"); else Input.down.add(b);
});
addEventListener("keyup", e => Input.release(Input.forKey(e.key)));
const activeTouchPointers = new Map();

function releaseTouchPointer(pointerId) {
  const button = activeTouchPointers.get(pointerId);
  if (!button) return;
  activeTouchPointers.delete(pointerId);
  if (![...activeTouchPointers.values()].includes(button)) Input.release(button);
}

function clearTransientInput() {
  Input.down.clear();
  Input.edge.clear();
  Input.padWas.clear();
  activeTouchPointers.clear();
}

addEventListener("blur", clearTransientInput);
document.addEventListener("visibilitychange", () => {
  if (document.hidden) clearTransientInput();
});

// ---------------------------------------------------------------- the on-screen pad
const touchPad = document.getElementById("touch");
const touchSetting = query.get("touch");
if (touchSetting === "1") {
  touchPad.hidden = false;
} else if (touchSetting === "0") {
  touchPad.hidden = true;
} else if (matchMedia("(pointer: coarse)").matches || isPiKiosk) {
  touchPad.hidden = false;
}

document.querySelectorAll("[data-key]").forEach(el => {
  el.addEventListener("pointerdown", e => {
    e.preventDefault();
    const button = el.dataset.key;
    activeTouchPointers.set(e.pointerId, button);
    Input.press(button, "touch");
    el.setPointerCapture?.(e.pointerId);
  });
  const up = e => releaseTouchPointer(e.pointerId);
  el.addEventListener("pointerup", up);
  el.addEventListener("pointercancel", up);
  el.addEventListener("lostpointercapture", up);

  // Some kiosk touchscreen/browser combinations visually activate a button
  // but fail to deliver its pointer sequence consistently. A click is the
  // browser's completed-activation fallback; record a one-step press so the
  // game's next tick can consume it even though the pointer is already up.
  el.addEventListener("click", () => {
    const button = el.dataset.key;
    Input.press(button, "touch-click");
    Input.release(button);
  });
});

// ---------------------------------------------------------------- tapping the screen counts as A
let tapNext = null;
cv.addEventListener("pointerdown", e => {
  // In Pi kiosk mode, only the visible button controls should activate the
  // game. A tap on the artwork/background must not count as A or select a menu.
  if (isPiKiosk) return;
  if (e.target !== cv) return;
  const r = cv.getBoundingClientRect();
  tapNext = { x: (e.clientX - r.left) / r.width * W, y: (e.clientY - r.top) / r.height * H };
  Input.press("a");
});
for (const ev of ["pointerup", "pointercancel", "pointerleave"]) cv.addEventListener(ev, () => Input.release("a"));
