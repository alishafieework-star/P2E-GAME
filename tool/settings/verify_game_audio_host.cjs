const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const source = fs.readFileSync(path.resolve(__dirname, '../../lib/features/games/src/stage/game_audio_host.dart'), 'utf8');
const body = source.match(/static const _body = r'''([\s\S]*?)''';/)[1];
function host(child = false) {
  class Element { querySelectorAll() { return []; } attachShadow() { return new Element(); } }
  class Media extends Element {
    constructor() { super(); this.nativeVolume = 1; this.nativeMuted = false; this.isConnected = false; this.nodeType = 1; this.paused = true; this.events = {}; }
    matches() { return true; }
    get volume() { return this.nativeVolume; }
    set volume(value) { if (!Number.isFinite(+value) || +value < 0 || +value > 1) throw new RangeError(); if (!this.volumeLocked) this.nativeVolume = +value; }
    get muted() { return this.nativeMuted; }
    set muted(value) { this.nativeMuted = !!value; }
    addEventListener(type, fn) { this.events[type] = fn; }
    play() { this.paused = false; return Promise.resolve(); }
    pause() { this.paused = true; }
  }
  class Node {
    constructor(context) { this.context = context; this.outputs = []; }
    connect(destination) { this.outputs.push(destination); return destination; }
    disconnect(destination) { this.outputs = destination ? this.outputs.filter(x => x !== destination) : []; }
  }
  class Context {
    constructor() { this.destination = new Node(this); }
    createGain() { const node = new Node(this); node.gain = {value: 1}; return node; }
    createMediaElementSource() { return new Node(this); }
    addEventListener() {}
  }
  class Offline extends Context {}
  const events = {};
  const parent = {postMessage() {}};
  const mutations = [];
  const doc = new Element();
  const documentEvents = {};
  doc.hidden = false;
  doc.addEventListener = (name, callback) => { documentEvents[name] = callback; };
  const sandbox = {Element, HTMLMediaElement: Media, AudioNode: Node, AudioContext: Context,
    OfflineAudioContext: Offline, MutationObserver: class { constructor(fn) { mutations.push(fn); } observe() {} },
    document: doc, frames: [], addEventListener(type, fn) { events[type] = fn; }};
  sandbox.window = sandbox; sandbox.parent = child ? parent : sandbox; sandbox.top = child ? parent : sandbox;
  vm.createContext(sandbox);
  vm.runInContext(`(() => { const initialMaster = 80; const initialMono = false; const initialBackground = false; ${body} })();`, sandbox);
  return {api: sandbox.__mygameAudioHost, Media, Context, Offline, Node, events, parent, mutations,
    hide(hidden) { doc.hidden = hidden; documentEvents.visibilitychange(); }};
}
const h = host();
const media = new h.Media(); media.volume = 0.5; media.play();
assert.equal(media.volume, 0.5); assert.equal(media.nativeVolume, 0.4);
h.mutations[0]([{addedNodes: [], removedNodes: [media]}]);
h.api.setMaster(0); assert.equal(media.nativeMuted, true); assert.equal(media.nativeVolume, 0);
media.volume = 0.7; h.api.setMaster(25); assert.ok(Math.abs(media.nativeVolume - .175) < 1e-9);
media.muted = true; h.api.setMaster(80); assert.equal(media.nativeMuted, true);
media.muted = false; assert.equal(media.nativeMuted, false);
const context = new h.Context(); const oscillator = new h.Node(context);
assert.equal(oscillator.connect(context.destination), context.destination);
const bus = oscillator.outputs[0]; assert.notEqual(bus, context.destination); assert.equal(bus.gain.value, .8);
h.api.setMono(true); assert.equal(bus.channelCount, 1); assert.equal(bus.channelCountMode, 'explicit');
h.api.setMono(false); assert.equal(bus.channelCountMode, 'max');
h.api.setMaster(25); assert.equal(bus.gain.value, .25);
h.hide(true); assert.equal(bus.gain.value, 0); assert.equal(media.nativeMuted, true);
h.api.setBackground(true); assert.equal(bus.gain.value, .25); assert.equal(media.nativeMuted, false);
h.api.setBackground(false); assert.equal(bus.gain.value, 0);
h.hide(false); assert.equal(bus.gain.value, .25); assert.equal(media.nativeMuted, false);
oscillator.disconnect(context.destination); assert.equal(oscillator.outputs.length, 0);
const mediaSource = context.createMediaElementSource(media); mediaSource.connect(context.destination);
assert.equal(media.nativeVolume, .7); // host gain owns Master once; no media double scaling.
h.api.setMaster(0); assert.equal(media.nativeMuted, true); assert.equal(bus.gain.value, 0);
h.api.setMaster(25); assert.equal(media.nativeMuted, false);
const offline = new h.Offline(); const generatedAsset = new h.Node(offline); generatedAsset.connect(offline.destination);
assert.equal(generatedAsset.outputs[0], offline.destination);
assert.equal(h.api.setMaster(101), null); assert.equal(h.api.inspect().master, 25);
const nested = host(true); const nestedMedia = new nested.Media(); nestedMedia.play();
assert.equal(nestedMedia.nativeMuted, true);
nested.events.message({source: nested.parent, data: {type:'mygame.host-audio.master', master:25}});
assert.equal(nestedMedia.nativeVolume, .25); assert.equal(nestedMedia.nativeMuted, false);
nested.events.message({source: {}, data: {type:'mygame.host-audio.master', master:100}});
assert.equal(nestedMedia.nativeVolume, .25);
nested.events.message({source: nested.parent, data: {type:'mygame.host-audio.master', master:25, mono:true}});
const childContext = new nested.Context(); const childSource = new nested.Node(childContext); childSource.connect(childContext.destination);
assert.equal(childSource.outputs[0].channelCount, 1);
assert.equal(childSource.outputs[0].channelCountMode, 'explicit');
const limited = host(); const fixed = new limited.Media(); fixed.volumeLocked = true; fixed.play();
assert.equal(limited.api.setMaster(25).limitedMedia, 1);
limited.api.setMaster(0); assert.equal(fixed.nativeMuted, true);
console.log('Host hooks passed: independent media gain/mute, retained game intent, realtime destination gain, disconnect semantics, no double scaling, offline assets and child-frame handshake. This Node harness is not native audio evidence.');
