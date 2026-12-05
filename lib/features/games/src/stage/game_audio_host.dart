import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Neutral hosts may provide support; product bootstrap binds the native check.
final gameAudioDocumentStartProvider = FutureProvider<bool>((_) async => true);

/// D-264: host Master is independent of a game's optional channel SDK.
abstract final class GameAudioHost {
  static String install(
    int master, {
    bool mono = false,
    bool background = false,
  }) {
    RangeError.checkValueInInterval(master, 0, 100, 'master');
    return '(() => { const initialMaster = $master; const initialMono = $mono; const initialBackground = $background; $_body })();';
  }

  static Future<Map<String, Object?>?> apply(
    int master,
    Future<Object?> Function(String source) evaluate, {
    bool mono = false,
    bool background = false,
  }) async {
    RangeError.checkValueInInterval(master, 0, 100, 'master');
    final result = await evaluate('''
      (() => {
        const host = window.__mygameAudioHost;
        if (!host || !host.setMono($mono) || !host.setBackground($background)) return null;
        return JSON.stringify(host.setMaster($master));
      })();
    ''');
    if (result is! String) return null;
    try {
      final receipt = jsonDecode(result);
      if (receipt is Map<String, dynamic> &&
          receipt['version'] == 1 &&
          receipt['master'] == master &&
          receipt['mono'] == mono &&
          receipt['background'] == background &&
          receipt['media'] is int &&
          receipt['contexts'] is int) {
        return receipt;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  static const _body = r'''
    if (window.__mygameAudioHost) return;
    const isTop = window === window.top;
    let master = isTop ? initialMaster : 0;
    let mono = initialMono;
    let background = initialBackground;
    const effectiveMaster = () => !background && document.hidden ? 0 : master;
    const media = new Set();
    const records = new WeakMap();
    const contexts = new Map();
    const proto = window.HTMLMediaElement && HTMLMediaElement.prototype;
    const volume = proto && Object.getOwnPropertyDescriptor(proto, 'volume');
    const muted = proto && Object.getOwnPropertyDescriptor(proto, 'muted');
    const originalPlay = proto && proto.play;
    const originalPause = proto && proto.pause;
    const nodeConnect = window.AudioNode && AudioNode.prototype.connect;
    const nodeDisconnect = window.AudioNode && AudioNode.prototype.disconnect;

    function sync(element, record) {
      const gain = record.routed ? 1 : effectiveMaster() / 100;
      const effective = record.volume * gain;
      if (Math.abs(volume.get.call(element) - effective) > 0.000001) volume.set.call(element, effective);
      const effectiveMute = record.muted || effectiveMaster() === 0;
      if (muted.get.call(element) !== effectiveMute) muted.set.call(element, effectiveMute);
    }
    function track(element) {
      let record = records.get(element);
      if (!record) {
        record = {volume: volume.get.call(element), muted: muted.get.call(element), routed: false};
        records.set(element, record);
        element.addEventListener('ended', () => { if (!element.isConnected) media.delete(element); });
        element.addEventListener('volumechange', () => {
          const actualVolume = volume.get.call(element);
          const actualMuted = muted.get.call(element);
          const expectedVolume = record.volume * (record.routed ? 1 : effectiveMaster() / 100);
          if (Math.abs(actualVolume - expectedVolume) > 0.000001) record.volume = actualVolume;
          if (actualMuted !== (record.muted || effectiveMaster() === 0)) record.muted = actualMuted;
          sync(element, record);
        });
      }
      media.add(element);
      sync(element, record);
      return record;
    }
    if (proto && volume && muted) {
      Object.defineProperty(proto, 'volume', {
        configurable: volume.configurable, enumerable: volume.enumerable,
        get() { return records.has(this) ? records.get(this).volume : volume.get.call(this); },
        set(value) {
          // Validate without briefly writing unscaled volume to a playing node.
          if (typeof value === 'bigint') { volume.set.call(this, value); return; }
          const requested = Number(value);
          if (!Number.isFinite(requested) || requested < 0 || requested > 1) {
            volume.set.call(this, requested); return;
          }
          const record = records.get(this) || track(this);
          record.volume = requested; sync(this, record);
        }
      });
      Object.defineProperty(proto, 'muted', {
        configurable: muted.configurable, enumerable: muted.enumerable,
        get() { return records.has(this) ? records.get(this).muted : muted.get.call(this); },
        set(value) {
          const record = records.get(this) || track(this);
          record.muted = !!value; sync(this, record);
        }
      });
      proto.play = function(...args) { track(this); return originalPlay.apply(this, args); };
      proto.pause = function(...args) {
        const result = originalPause.apply(this, args);
        if (!this.isConnected) media.delete(this);
        return result;
      };
      const observe = root => {
        const discover = node => {
          if (node.nodeType !== 1) return;
          if (node.matches('audio,video')) track(node);
          node.querySelectorAll('audio,video').forEach(track);
        };
        root.querySelectorAll('audio,video').forEach(track);
        new MutationObserver(changes => changes.forEach(change => {
          change.addedNodes.forEach(discover);
          change.removedNodes.forEach(node => {
            if (node.nodeType === 1) {
              if (node.matches('audio,video') && (node.paused || node.ended)) media.delete(node);
              node.querySelectorAll('audio,video').forEach(element => {
                if (element.paused || element.ended) media.delete(element);
              });
            }
          });
        })).observe(root, {childList: true, subtree: true});
      };
      observe(document);
      const attachShadow = Element.prototype.attachShadow;
      Element.prototype.attachShadow = function(...args) {
        const root = attachShadow.apply(this, args); observe(root); return root;
      };
    }

    function hostBus(context) {
      let bus = contexts.get(context);
      if (!bus) {
        bus = context.createGain();
        bus.gain.value = effectiveMaster() / 100;
        bus.channelCount = mono ? 1 : 2;
        bus.channelCountMode = mono ? 'explicit' : 'max';
        bus.channelInterpretation = 'speakers';
        nodeConnect.call(bus, context.destination);
        contexts.set(context, bus);
        context.addEventListener('statechange', () => {
          if (context.state === 'closed') contexts.delete(context);
        });
      }
      return bus;
    }
    if (nodeConnect) {
      AudioNode.prototype.connect = function(destination, ...ports) {
        const context = this.context;
        const offline = window.OfflineAudioContext && context instanceof OfflineAudioContext;
        const hosted = !offline && destination === context.destination;
        const result = nodeConnect.call(this, hosted ? hostBus(context) : destination, ...ports);
        return hosted ? destination : result;
      };
      AudioNode.prototype.disconnect = function(...args) {
        if (args[0] === this.context.destination && contexts.has(this.context)) {
          args[0] = contexts.get(this.context);
        }
        return nodeDisconnect.apply(this, args);
      };
      for (const name of ['AudioContext', 'webkitAudioContext']) {
        const Context = window[name];
        if (!Context || !Context.prototype.createMediaElementSource) continue;
        const createSource = Context.prototype.createMediaElementSource;
        Context.prototype.createMediaElementSource = function(element) {
          const source = createSource.call(this, element);
          const record = track(element); record.routed = true; sync(element, record);
          return source;
        };
      }
    }

    function broadcast() {
      for (let i = 0; i < window.frames.length; i++) {
        window.frames[i].postMessage({type: 'mygame.host-audio.master', master, mono, background}, '*');
      }
    }
    function setMaster(value) {
      if (!Number.isInteger(value) || value < 0 || value > 100) return null;
      master = value;
      media.forEach(element => sync(element, records.get(element)));
      contexts.forEach(bus => { bus.gain.value = effectiveMaster() / 100; });
      broadcast();
      const limitedMedia = Array.from(media).filter(element => {
        const record = records.get(element);
        return !record.routed && effectiveMaster() > 0 && effectiveMaster() < 100 &&
          Math.abs(volume.get.call(element) - record.volume * effectiveMaster() / 100) > 0.00001;
      }).length;
      const monoContexts = Array.from(contexts.values()).filter(bus =>
        bus.channelCount === 1 && bus.channelCountMode === 'explicit').length;
      const limitedMonoMedia = mono ? Array.from(media).filter(element => !records.get(element).routed).length : 0;
      return {version: 1, master, mono, background, effectiveMaster: effectiveMaster(), monoContexts, limitedMonoMedia, media: media.size, contexts: contexts.size, limitedMedia};
    }
    function setBackground(value) {
      if (typeof value !== 'boolean') return false;
      background = value;
      setMaster(master);
      return true;
    }
    document.addEventListener('visibilitychange', () => setMaster(master));
    function setMono(value) {
      if (typeof value !== 'boolean') return false;
      mono = value;
      contexts.forEach(bus => {
        bus.channelCount = mono ? 1 : 2;
        bus.channelCountMode = mono ? 'explicit' : 'max';
      });
      broadcast();
      return true;
    }
    window.addEventListener('message', event => {
      const message = event.data;
      if (!message || typeof message !== 'object') return;
      if (!isTop && event.source === window.parent && message.type === 'mygame.host-audio.master') {
        if (typeof message.mono === 'boolean') setMono(message.mono);
        if (typeof message.background === 'boolean') setBackground(message.background);
        setMaster(message.master);
      } else if (message.type === 'mygame.host-audio.ready') {
        for (let i = 0; i < window.frames.length; i++) {
          if (event.source === window.frames[i]) {
            event.source.postMessage({type: 'mygame.host-audio.master', master, mono, background}, '*');
          }
        }
      }
    });
    function inspect() {
      return {
        master, mono, background, effectiveMaster: effectiveMaster(),
        volumes: Array.from(media, element => volume.get.call(element)),
        muted: Array.from(media, element => muted.get.call(element)),
        gains: Array.from(contexts.values(), bus => bus.gain.value),
        channelCounts: Array.from(contexts.values(), bus => bus.channelCount),
        channelModes: Array.from(contexts.values(), bus => bus.channelCountMode)
      };
    }
    Object.defineProperty(window, '__mygameAudioHost', {value: Object.freeze({setMaster, setMono, setBackground, inspect})});
    if (!isTop) window.parent.postMessage({type: 'mygame.host-audio.ready'}, '*');
  ''';
}
