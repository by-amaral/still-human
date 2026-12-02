/* Original procedural sound, synthesized with Web Audio. */
(() => {
  "use strict";
  class ShelterSound {
    constructor() {
      this.context = null;
      this.enabled = false;
      this.scene = "morning";
      this.muteTimer = 0;
      this.lastEffect = 0;
      this.radioTimer = 0;
      this.voices = new Set();
    }

    create() {
      const Audio = window.AudioContext || window.webkitAudioContext;
      if (!Audio) throw new Error("Audio unavailable");
      this.context = new Audio();
      const ctx = this.context;
      this.master = ctx.createGain();
      this.master.gain.value = 0;
      const limiter = ctx.createDynamicsCompressor();
      limiter.threshold.value = -18;
      limiter.ratio.value = 6;
      this.master.connect(limiter).connect(ctx.destination);

      this.noise = ctx.createBuffer(1, ctx.sampleRate * 4, ctx.sampleRate);
      const data = this.noise.getChannelData(0);
      for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
      const room = ctx.createBufferSource();
      room.buffer = this.noise;
      room.loop = true;
      this.airFilter = ctx.createBiquadFilter();
      this.airFilter.type = "lowpass";
      this.airFilter.frequency.value = 230;
      this.ambience = ctx.createGain();
      this.ambience.gain.value = 0.035;
      room.connect(this.airFilter).connect(this.ambience).connect(this.master);
      room.start();
      this.setScene(this.scene);
    }

    async toggle() {
      clearTimeout(this.muteTimer);
      this.enabled = !this.enabled;
      if (this.enabled) {
        try {
          if (!this.context) this.create();
          await this.context.resume();
          if (this.enabled && !document.hidden) {
            this.master.gain.setTargetAtTime(
              0.7,
              this.context.currentTime,
              0.12,
            );
            this.play("switch");
            this.scheduleRadio(500);
          }
        } catch (error) {
          this.enabled = false;
          if (this.master) this.master.gain.value = 0;
          throw error;
        }
      } else if (this.context) {
        this.stopRadio();
        this.master.gain.setTargetAtTime(0, this.context.currentTime, 0.025);
        this.muteTimer = setTimeout(() => {
          if (!this.enabled) this.context.suspend().catch(() => {});
        }, 100);
      }
      return this.enabled;
    }

    setScene(scene) {
      const changed = scene !== this.scene;
      this.scene = scene;
      if (!this.context) return;
      const values = {
        morning: [270, 0.026],
        shelter: [190, 0.036],
        diary: [130, 0.025],
        radio: [2500, 0.12],
      }[scene] || [190, 0.03];
      this.airFilter.frequency.setTargetAtTime(
        values[0],
        this.context.currentTime,
        1.2,
      );
      this.ambience.gain.setTargetAtTime(
        values[1],
        this.context.currentTime,
        1.2,
      );
      if (changed) {
        this.stopRadio();
        this.scheduleRadio(500);
      }
    }

    radioActive() {
      return (
        this.enabled &&
        this.scene === "radio" &&
        !document.hidden &&
        this.context?.state === "running"
      );
    }

    stopRadio() {
      clearTimeout(this.radioTimer);
      this.radioTimer = 0;
      for (const voice of this.voices) {
        voice.gain.gain.cancelScheduledValues(this.context.currentTime);
        voice.gain.gain.setTargetAtTime(0, this.context.currentTime, 0.015);
        voice.source.stop(this.context.currentTime + 0.06);
      }
      this.voices.clear();
    }

    scheduleRadio(delay = 3500 + Math.random() * 2500) {
      clearTimeout(this.radioTimer);
      if (!this.radioActive()) return;
      this.radioTimer = setTimeout(() => {
        if (!this.radioActive()) return;
        this.transmit();
        this.scheduleRadio();
      }, delay);
    }

    retune() {
      this.stopRadio();
      this.scheduleRadio(450);
    }

    transmit() {
      const ctx = this.context;
      // Vowel formants and broken syllabic rhythms suggest a distant voice.
      // No spoken words, recordings, or character impersonation are used.
      const vowels = [
        [730, 1090, 2440],
        [530, 1840, 2480],
        [270, 2290, 3010],
        [570, 840, 2410],
        [300, 870, 2240],
      ];
      let at = ctx.currentTime + 0.025;
      const pitch = 95 + Math.random() * 65;
      const syllables = 5 + Math.floor(Math.random() * 6);
      for (let i = 0; i < syllables; i++) {
        const length = 0.07 + Math.random() * 0.16;
        const oscillator = ctx.createOscillator();
        oscillator.type = "sawtooth";
        oscillator.frequency.setValueAtTime(
          pitch * (0.9 + Math.random() * 0.25),
          at,
        );
        oscillator.frequency.linearRampToValueAtTime(
          pitch * (0.85 + Math.random() * 0.2),
          at + length,
        );
        const gain = ctx.createGain();
        gain.gain.setValueAtTime(0, ctx.currentTime);
        gain.gain.setValueAtTime(0, at);
        gain.gain.linearRampToValueAtTime(
          0.1 + Math.random() * 0.06,
          at + 0.025,
        );
        gain.gain.exponentialRampToValueAtTime(0.0001, at + length);
        gain.connect(this.master);
        const filters = vowels[Math.floor(Math.random() * vowels.length)].map(
          (frequency) => {
            const filter = ctx.createBiquadFilter();
            filter.type = "bandpass";
            filter.frequency.value = frequency;
            filter.Q.value = 7;
            oscillator.connect(filter).connect(gain);
            return filter;
          },
        );
        this.trackVoice(oscillator, gain, filters, at, length);

        // A short consonant-like burst sits between the voiced syllables.
        if (Math.random() > 0.4) {
          const crackle = ctx.createBufferSource();
          crackle.buffer = this.noise;
          const filter = ctx.createBiquadFilter();
          filter.type = "bandpass";
          filter.frequency.value = 1400 + Math.random() * 1800;
          filter.Q.value = 0.8;
          const hiss = ctx.createGain();
          hiss.gain.setValueAtTime(0, ctx.currentTime);
          hiss.gain.setValueAtTime(0, at);
          hiss.gain.linearRampToValueAtTime(0.035, at + 0.008);
          hiss.gain.exponentialRampToValueAtTime(0.0001, at + 0.055);
          crackle.connect(filter).connect(hiss).connect(this.master);
          this.trackVoice(crackle, hiss, [filter], at, 0.06);
        }
        at += length + 0.025 + Math.random() * (i % 3 === 2 ? 0.3 : 0.07);
      }
    }

    trackVoice(source, gain, filters, at, duration) {
      const voice = { source, gain };
      this.voices.add(voice);
      source.onended = () => {
        source.disconnect();
        gain.disconnect();
        filters.forEach((filter) => filter.disconnect());
        this.voices.delete(voice);
      };
      source.start(at);
      source.stop(at + duration + 0.02);
    }

    play(kind) {
      if (
        !this.enabled ||
        !this.context ||
        this.context.state !== "running" ||
        document.hidden
      )
        return;
      const ctx = this.context;
      const now = ctx.currentTime;
      if (now - this.lastEffect < 0.055) return;
      this.lastEffect = now;
      const profiles = {
        wood: [0.16, 450, 0.17],
        fabric: [0.22, 900, 0.085],
        metal: [0.12, 2500, 0.065],
        paper: [0.55, 1800, 0.1],
        tune: [0.36, 3000, 0.085],
        switch: [0.075, 1400, 0.09],
      };
      const [duration, frequency, peak] = profiles[kind] || profiles.wood;
      const source = ctx.createBufferSource();
      source.buffer = this.noise;
      const filter = ctx.createBiquadFilter();
      filter.type = "bandpass";
      filter.frequency.setValueAtTime(frequency, now);
      filter.Q.value = kind === "metal" ? 5 : 0.65;
      if (kind === "tune")
        filter.frequency.exponentialRampToValueAtTime(480, now + duration);
      const envelope = ctx.createGain();
      envelope.gain.setValueAtTime(0, now);
      envelope.gain.linearRampToValueAtTime(peak, now + 0.008);
      envelope.gain.exponentialRampToValueAtTime(0.0001, now + duration);
      source.connect(filter).connect(envelope).connect(this.master);
      source.start(now, Math.random());
      source.stop(now + duration + 0.025);
      source.onended = () => {
        source.disconnect();
        filter.disconnect();
        envelope.disconnect();
      };
      if (kind === "wood" || kind === "metal") {
        const oscillator = ctx.createOscillator();
        const tone = ctx.createGain();
        oscillator.frequency.setValueAtTime(kind === "wood" ? 150 : 720, now);
        oscillator.frequency.exponentialRampToValueAtTime(
          kind === "wood" ? 65 : 400,
          now + 0.1,
        );
        tone.gain.setValueAtTime(0.07, now);
        tone.gain.exponentialRampToValueAtTime(0.0001, now + 0.13);
        oscillator.connect(tone).connect(this.master);
        oscillator.start(now);
        oscillator.stop(now + 0.15);
        oscillator.onended = () => {
          oscillator.disconnect();
          tone.disconnect();
        };
      }
    }

    visibility() {
      if (!this.context) return;
      if (document.hidden) {
        this.stopRadio();
        this.context.suspend().catch(() => {});
      } else if (this.enabled) {
        this.context
          .resume()
          .then(() => this.scheduleRadio(500))
          .catch(() => {});
      }
    }
  }
  window.ShelterSound = ShelterSound;
})();
