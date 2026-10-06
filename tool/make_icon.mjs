// Draws the Notes App launcher icon and writes it as a PNG.
//
// No image library is involved: shapes are evaluated analytically per pixel
// with 4x4 supersampling for anti-aliasing, then encoded as an RGBA PNG using
// Node's built-in zlib.
import { deflateSync } from 'node:zlib';
import { writeFileSync } from 'node:fs';

const SIZE = 1024;
const SS = 4; // supersampling factor per axis

// ---------- PNG encoding ----------

const crcTable = (() => {
  const t = new Int32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c;
  }
  return t;
})();

const crc32 = (buf) => {
  let c = 0xffffffff;
  for (const b of buf) c = crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
};

const chunk = (type, data) => {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const body = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(body));
  return Buffer.concat([len, body, crc]);
};

function encodePng(rgba, size) {
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0);
  ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; // bit depth
  ihdr[9] = 6; // colour type: RGBA
  // 10..12 stay zero: deflate, adaptive filtering, no interlace

  // One filter byte (0 = None) in front of every scanline.
  const raw = Buffer.alloc(size * (size * 4 + 1));
  for (let y = 0; y < size; y++) {
    const src = y * size * 4;
    const dst = y * (size * 4 + 1);
    raw[dst] = 0;
    rgba.copy(raw, dst + 1, src, src + size * 4);
  }

  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

// ---------- geometry ----------

/** True when (x, y) lies inside a rounded rectangle. */
function inRoundRect(x, y, x0, y0, x1, y1, r) {
  if (x < x0 || x > x1 || y < y0 || y > y1) return false;
  const cx = Math.min(Math.max(x, x0 + r), x1 - r);
  const cy = Math.min(Math.max(y, y0 + r), y1 - r);
  const dx = x - cx;
  const dy = y - cy;
  return dx * dx + dy * dy <= r * r;
}

const hex = (h) => [
  parseInt(h.slice(1, 3), 16),
  parseInt(h.slice(3, 5), 16),
  parseInt(h.slice(5, 7), 16),
];

const INDIGO_TOP = hex('#6A8BFF');
const INDIGO_BOTTOM = hex('#3B5BDB');
const WHITE = hex('#FFFFFF');
const AMBER = hex('#FFC857');
const INK = hex('#4C6EF5');

/**
 * Builds one icon.
 *
 * @param withBackground draw the indigo plate (false yields a transparent
 *   foreground layer for Android's adaptive icon).
 * @param scale size of the page relative to the canvas. The adaptive
 *   foreground is drawn near full-bleed because flutter_launcher_icons wraps
 *   it in a 16% inset, which is what lands it inside the safe zone.
 */
function render({ withBackground, scale }) {
  const rgba = Buffer.alloc(SIZE * SIZE * 4);
  const c = SIZE / 2;

  // Page geometry, centred and scaled.
  const pw = 460 * scale;
  const ph = 560 * scale;
  const px0 = c - pw / 2;
  const px1 = c + pw / 2;
  const py0 = c - ph / 2;
  const py1 = c + ph / 2;
  const pr = 56 * scale;

  // Three text bars: [insetLeft, insetRight, centreY, colour]
  const barH = 44 * scale;
  const bars = [
    [70 * scale, 70 * scale, py0 + 148 * scale, AMBER],
    [70 * scale, 70 * scale, py0 + 280 * scale, INK],
    [70 * scale, 200 * scale, py0 + 412 * scale, INK],
  ];

  const plateR = 232;

  for (let y = 0; y < SIZE; y++) {
    for (let x = 0; x < SIZE; x++) {
      let r = 0;
      let g = 0;
      let b = 0;
      let a = 0;

      for (let sy = 0; sy < SS; sy++) {
        for (let sx = 0; sx < SS; sx++) {
          const fx = x + (sx + 0.5) / SS;
          const fy = y + (sy + 0.5) / SS;

          let sr = 0;
          let sg = 0;
          let sb = 0;
          let sa = 0;

          if (withBackground && inRoundRect(fx, fy, 0, 0, SIZE, SIZE, plateR)) {
            const t = fy / SIZE;
            sr = INDIGO_TOP[0] + (INDIGO_BOTTOM[0] - INDIGO_TOP[0]) * t;
            sg = INDIGO_TOP[1] + (INDIGO_BOTTOM[1] - INDIGO_TOP[1]) * t;
            sb = INDIGO_TOP[2] + (INDIGO_BOTTOM[2] - INDIGO_TOP[2]) * t;
            sa = 255;
          }

          if (inRoundRect(fx, fy, px0, py0, px1, py1, pr)) {
            [sr, sg, sb] = WHITE;
            sa = 255;
          }

          for (const [insetL, insetR, cy, colour] of bars) {
            if (
              inRoundRect(
                fx,
                fy,
                px0 + insetL,
                cy - barH / 2,
                px1 - insetR,
                cy + barH / 2,
                barH / 2,
              )
            ) {
              [sr, sg, sb] = colour;
              sa = 255;
            }
          }

          r += sr;
          g += sg;
          b += sb;
          a += sa;
        }
      }

      const n = SS * SS;
      const i = (y * SIZE + x) * 4;
      rgba[i] = Math.round(r / n);
      rgba[i + 1] = Math.round(g / n);
      rgba[i + 2] = Math.round(b / n);
      rgba[i + 3] = Math.round(a / n);
    }
  }

  return encodePng(rgba, SIZE);
}

const out = process.argv[2];
writeFileSync(`${out}/icon.png`, render({ withBackground: true, scale: 1 }));
writeFileSync(
  `${out}/icon_foreground.png`,
  render({ withBackground: false, scale: 1.5 }),
);
console.log('wrote icon.png and icon_foreground.png');
