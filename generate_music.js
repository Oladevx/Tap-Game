const fs = require('fs');
const path = require('path');

const sampleRate = 22050;

function createWavHeader(numSamples, sampleRate, numChannels, bitsPerSample) {
  const blockAlign = numChannels * (bitsPerSample / 8);
  const byteRate = sampleRate * blockAlign;
  const dataSize = numSamples * blockAlign;
  const chunkLength = 36 + dataSize;
  const buffer = Buffer.alloc(44);

  buffer.write('RIFF', 0);
  buffer.writeUInt32LE(chunkLength, 4);
  buffer.write('WAVE', 8);
  buffer.write('fmt ', 12);
  buffer.writeUInt32LE(16, 16);
  buffer.writeUInt16LE(1, 20); // PCM format
  buffer.writeUInt16LE(numChannels, 22);
  buffer.writeUInt32LE(sampleRate, 24);
  buffer.writeUInt32LE(byteRate, 28);
  buffer.writeUInt16LE(blockAlign, 32);
  buffer.writeUInt16LE(bitsPerSample, 34);
  buffer.write('data', 36);
  buffer.writeUInt32LE(dataSize, 40);

  return buffer;
}

function synthesizeLoop(duration, triggers) {
  const numSamples = Math.floor(duration * sampleRate);
  const dataBuffer = Buffer.alloc(numSamples * 2); // 16-bit

  const activeVoices = [];

  for (let i = 0; i < numSamples; i++) {
    const t = i / sampleRate;

    // Check triggers
    for (const trig of triggers) {
      if (Math.abs(t - trig.time) < 0.5 / sampleRate) {
        activeVoices.push({
          type: trig.type,
          freq: trig.freq || 0,
          freqs: trig.freqs || [],
          startTime: t,
        });
      }
    }

    let sampleVal = 0;
    for (let j = activeVoices.length - 1; j >= 0; j--) {
      const voice = activeVoices[j];
      const elapsed = t - voice.startTime;

      let val = 0;
      let finished = false;

      if (voice.type === 'kick') {
        if (elapsed > 0.3) {
          finished = true;
        } else {
          const amp = Math.exp(-15 * elapsed);
          val = Math.sin(2 * Math.PI * 130 * (1 - Math.exp(-28 * elapsed)) / 28) * amp * 0.75;
        }
      } else if (voice.type === 'rim') {
        if (elapsed > 0.12) {
          finished = true;
        } else {
          const amp = Math.exp(-35 * elapsed);
          val = Math.sin(2 * Math.PI * 1000 * (1 - Math.exp(-100 * elapsed)) / 100) * amp * 0.4;
        }
      } else if (voice.type === 'clave') {
        if (elapsed > 0.06) {
          finished = true;
        } else {
          const amp = Math.exp(-120 * elapsed);
          val = Math.sin(2 * Math.PI * 2200 * elapsed) * amp * 0.2;
        }
      } else if (voice.type === 'shaker') {
        if (elapsed > 0.04) {
          finished = true;
        } else {
          const amp = Math.exp(-140 * elapsed);
          val = (Math.random() * 2 - 1) * amp * 0.12;
        }
      } else if (voice.type === 'conga') {
        if (elapsed > 0.15) {
          finished = true;
        } else {
          const amp = Math.exp(-30 * elapsed);
          val = Math.sin(2 * Math.PI * voice.freq * elapsed) * amp * 0.35;
        }
      } else if (voice.type === 'bass') {
        if (elapsed > 0.45) {
          finished = true;
        } else {
          const amp = Math.exp(-6 * elapsed);
          const fundamental = Math.sin(2 * Math.PI * voice.freq * elapsed);
          const harmonic = Math.sin(4 * Math.PI * voice.freq * elapsed);
          val = (fundamental + 0.3 * harmonic) * amp * 0.5;
        }
      } else if (voice.type === 'pad') {
        if (elapsed > 1.2) {
          finished = true;
        } else {
          // Attack swell + decay envelope
          const amp = Math.exp(-2.2 * elapsed) * (1.0 - Math.exp(-9.0 * elapsed));
          let chordVal = 0;
          for (const f of voice.freqs) {
            // Chorus/detuning mix
            const o1 = Math.sin(2 * Math.PI * f * elapsed);
            const o2 = Math.sin(2 * Math.PI * (f + 0.7) * elapsed);
            const o3 = Math.sin(2 * Math.PI * (f - 0.7) * elapsed);
            chordVal += (o1 + o2 + o3) / 3.0;
          }
          val = (chordVal / voice.freqs.length) * amp * 0.35;
        }
      } else if (voice.type === 'pluck') {
        if (elapsed > 0.3) {
          finished = true;
        } else {
          const amp = Math.exp(-16 * elapsed);
          // High-pitch triangle pluck arpeggio note
          const phase = (elapsed * voice.freq) % 1.0;
          const triVal = Math.abs(2.0 * phase - 1.0) - 0.5;
          val = triVal * amp * 0.22;
        }
      }

      if (finished) {
        activeVoices.splice(j, 1);
      } else {
        sampleVal += val;
      }
    }

    sampleVal = Math.max(-1.0, Math.min(1.0, sampleVal));
    const intVal = Math.floor(sampleVal * 32767);
    dataBuffer.writeInt16LE(intVal, i * 2);
  }

  const headerBuffer = createWavHeader(numSamples, sampleRate, 1, 16);
  return Buffer.concat([headerBuffer, dataBuffer]);
}

// Frequencies reference: G minor key chord voicings
const Gm7 = [98.0, 116.5, 146.8, 174.6]; // G2, Bb2, D3, F3
const Cm7 = [65.4, 77.8, 98.0, 116.5];  // C2, Eb2, G2, Bb2
const F7 = [87.3, 110.0, 130.8, 155.6];  // F2, A2, C3, Eb3

// 1. Menu Loop: 110 BPM (2.18s)
const menuTriggers = [
  // Kick on 1 and 3
  { time: 0.0, type: 'kick' },
  { time: 1.09, type: 'kick' },
  // Rim on 2 and 4
  { time: 0.545, type: 'rim' },
  { time: 1.636, type: 'rim' },
  // Shaker on eighth notes
  { time: 0.0, type: 'shaker' }, { time: 0.272, type: 'shaker' },
  { time: 0.545, type: 'shaker' }, { time: 0.818, type: 'shaker' },
  { time: 1.09, type: 'shaker' }, { time: 1.363, type: 'shaker' },
  { time: 1.636, type: 'shaker' }, { time: 1.909, type: 'shaker' },
  // Congas polyrhythmic slap
  { time: 0.408, type: 'conga', freq: 196.0 }, // G3
  { time: 0.818, type: 'conga', freq: 261.6 }, // C4
  { time: 1.498, type: 'conga', freq: 196.0 },
  { time: 2.045, type: 'conga', freq: 261.6 },
  // Bass line (G minor)
  { time: 0.0, type: 'bass', freq: 98.0 },
  { time: 0.272, type: 'bass', freq: 116.5 },
  { time: 0.818, type: 'bass', freq: 130.8 },
  { time: 1.09, type: 'bass', freq: 98.0 },
  { time: 1.636, type: 'bass', freq: 146.8 },
  // Chord Pads
  { time: 0.0, type: 'pad', freqs: Gm7 },
  { time: 1.09, type: 'pad', freqs: Cm7 },
  // Guitar Plucks arpeggios (Gm / Cm outline)
  { time: 0.272, type: 'pluck', freq: 392.0 }, // G4
  { time: 0.545, type: 'pluck', freq: 466.2 }, // Bb4
  { time: 0.818, type: 'pluck', freq: 587.3 }, // D5
  { time: 1.363, type: 'pluck', freq: 392.0 },
  { time: 1.636, type: 'pluck', freq: 523.2 }, // C5
  { time: 1.909, type: 'pluck', freq: 466.2 },
];

// 2. Gameplay Loop: 125 BPM (1.92s)
const gameTriggers = [
  // Driving Kick
  { time: 0.0, type: 'kick' },
  { time: 0.48, type: 'kick' },
  { time: 0.96, type: 'kick' },
  { time: 1.44, type: 'kick' },
  // Rim & Snare
  { time: 0.48, type: 'rim' },
  { time: 1.20, type: 'rim' },
  { time: 1.44, type: 'rim' },
  // Shaker on sixteenth notes (very fast and driving!)
  { time: 0.0, type: 'shaker' }, { time: 0.12, type: 'shaker' },
  { time: 0.24, type: 'shaker' }, { time: 0.36, type: 'shaker' },
  { time: 0.48, type: 'shaker' }, { time: 0.60, type: 'shaker' },
  { time: 0.72, type: 'shaker' }, { time: 0.84, type: 'shaker' },
  { time: 0.96, type: 'shaker' }, { time: 1.08, type: 'shaker' },
  { time: 1.20, type: 'shaker' }, { time: 1.32, type: 'shaker' },
  { time: 1.44, type: 'shaker' }, { time: 1.56, type: 'shaker' },
  { time: 1.68, type: 'shaker' }, { time: 1.80, type: 'shaker' },
  // Congas Fills
  { time: 0.24, type: 'conga', freq: 196.0 },
  { time: 0.36, type: 'conga', freq: 261.6 },
  { time: 0.72, type: 'conga', freq: 220.0 }, // A3
  { time: 1.20, type: 'conga', freq: 261.6 },
  { time: 1.32, type: 'conga', freq: 196.0 },
  { time: 1.68, type: 'conga', freq: 220.0 },
  // Bass line driving syncopations
  { time: 0.0, type: 'bass', freq: 98.0 },
  { time: 0.18, type: 'bass', freq: 98.0 },
  { time: 0.48, type: 'bass', freq: 130.8 },
  { time: 0.66, type: 'bass', freq: 130.8 },
  { time: 0.96, type: 'bass', freq: 87.3 },
  { time: 1.14, type: 'bass', freq: 87.3 },
  { time: 1.44, type: 'bass', freq: 98.0 },
  { time: 1.62, type: 'bass', freq: 98.0 },
  // Pads chord progression
  { time: 0.0, type: 'pad', freqs: Gm7 },
  { time: 0.48, type: 'pad', freqs: Cm7 },
  { time: 0.96, type: 'pad', freqs: F7 },
  { time: 1.44, type: 'pad', freqs: Gm7 },
  // Fast high pluck syncopations
  { time: 0.12, type: 'pluck', freq: 587.3 },
  { time: 0.36, type: 'pluck', freq: 784.0 }, // G5
  { time: 0.60, type: 'pluck', freq: 523.2 },
  { time: 0.84, type: 'pluck', freq: 698.5 }, // F5
  { time: 1.08, type: 'pluck', freq: 440.0 }, // A4
  { time: 1.32, type: 'pluck', freq: 587.3 },
  { time: 1.56, type: 'pluck', freq: 784.0 },
  { time: 1.80, type: 'pluck', freq: 698.5 },
];

function main() {
  console.log('Generating procedural Afrobeat WAV music loops (richer instrumental edit)...');

  const menuWav = synthesizeLoop(2.18, menuTriggers);
  const gameWav = synthesizeLoop(1.92, gameTriggers);

  const paths = [
    'assets/audio',
    'web/assets/audio'
  ];

  for (const base of paths) {
    const dir = path.join(__dirname, base);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    fs.writeFileSync(path.join(dir, 'menu_music.wav'), menuWav);
    fs.writeFileSync(path.join(dir, 'game_music.wav'), gameWav);
    console.log(`Saved loops to: ${dir}`);
  }

  console.log('Richer instrumental Afrobeat loops generated successfully!');
}

main();
