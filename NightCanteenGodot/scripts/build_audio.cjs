const fs = require('fs');
const path = require('path');
const out = path.join(__dirname, '..', 'assets', 'audio');
fs.mkdirSync(out, { recursive: true });
const sr = 16000;
function wav(name, seconds, render) {
  const count = Math.round(seconds * sr);
  const buf = Buffer.alloc(44 + count * 2);
  buf.write('RIFF', 0); buf.writeUInt32LE(buf.length - 8, 4);
  buf.write('WAVEfmt ', 8); buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20); buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(sr, 24); buf.writeUInt32LE(sr * 2, 28);
  buf.writeUInt16LE(2, 32); buf.writeUInt16LE(16, 34);
  buf.write('data', 36); buf.writeUInt32LE(count * 2, 40);
  for (let i = 0; i < count; i++) {
    const v = Math.max(-1, Math.min(1, render(i / sr)));
    buf.writeInt16LE(Math.round(v * 32767), 44 + i * 2);
  }
  fs.writeFileSync(path.join(out, name), buf);
}
const tone = (f, t) => Math.sin(2 * Math.PI * f * t);
const bell = (f, age, length) => age < 0 || age > length ? 0 :
  (tone(f, age) + 0.25 * tone(f * 2, age)) * Math.exp(-5 * age / length);
wav('correct.wav', 1, t => 0.17 * bell(784, t, .48) + 0.17 * bell(1046.5, t-.15, .55) + 0.12 * bell(1318.5, t-.32, .65));
wav('wrong.wav', 1, t => 0.12 * bell(392, t, .52) + 0.10 * bell(329.63, t-.30, .65));
const phrases = [
  [523,659,784,659,587,698,880,698,523,659,784,659,587,0,659,523],
  [587,698,880,784,659,784,988,880,698,659,587,523,587,0,659,698],
  [659,784,1047,988,880,784,698,659,587,698,784,659,523,0,587,659],
  [784,698,659,587,523,659,784,880,988,880,784,659,587,0,523,523]
];
const melody = [0,1,0,2,0,1,3,2].flatMap(i => phrases[i]);
const bass = [262,0,220,0,175,0,196,0];
wav('bgm_60s.wav', 60, t => {
  const beat = Math.floor(t / .46875), age = t % .46875;
  const m = melody[beat % 128], b = bass[beat % 8];
  const lead = m ? .065 * bell(m, age, .44) : 0;
  const low = b ? .045 * tone(b, t) * Math.exp(-5 * age) : 0;
  return lead + low;
});
