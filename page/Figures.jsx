import React from "react";

/* One picture per feature, in the order strings.js lists them. They are
   drawn, not photographed: black, white and two greys, with no words in
   them — only timestamps and symbols — so one drawing serves every language. */

const INK = "#000000";
const PAPER = "#ffffff";
const LINE = "#e0e0e0";
const SOFT = "#c4c4c4";
const MUTED = "#6e6e6e";
const WASH = "#f6f6f6";
const MONO = "ui-monospace, SFMono-Regular, Menlo, monospace";

/* Feather-style glyphs on a 24 grid. */
const GLYPHS = {
  mic: <><path d="M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3z" /><path d="M19 10v2a7 7 0 0 1-14 0v-2" /><path d="M12 19v4M8 23h8" /></>,
  monitor: <><rect x="2" y="3" width="20" height="14" rx="2" /><path d="M8 21h8M12 17v4" /></>,
  speaker: <><path d="M11 5 6 9H2v6h4l5 4V5z" /><path d="M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07" /></>,
  cpu: <><rect x="4" y="4" width="16" height="16" rx="2" /><rect x="9" y="9" width="6" height="6" /><path d="M9 1v3M15 1v3M9 20v3M15 20v3M20 9h3M20 14h3M1 9h3M1 14h3" /></>,
  cloudOff: <><path d="M22.61 16.95A5 5 0 0 0 18 10h-1.26a8 8 0 0 0-7.05-6M5 5a8 8 0 0 0 4 15h9a5 5 0 0 0 1.7-.3" /><path d="M1 1l22 22" /></>,
};

const Glyph = ({ name, x, y, size, color = INK }) => (
  <g
    transform={`translate(${x} ${y}) scale(${size / 24})`}
    fill="none"
    stroke={color}
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
  >
    {GLYPHS[name]}
  </g>
);

const Figure = ({ width = 480, height = 300, children }) => (
  <svg viewBox={`0 0 ${width} ${height}`} role="presentation" aria-hidden="true">{children}</svg>
);

const Bar = ({ x, y, w, color = LINE, h = 8 }) => (
  <rect x={x} y={y} width={w} height={h} rx={h / 2} fill={color} />
);

/* A run of level bars standing on a centre line. */
const Wave = ({ x, cy, heights, step = 8, width = 4, color = INK }) => (
  <g>
    {heights.map((h, i) => (
      <rect key={i} x={x + i * step} y={cy - h / 2} width={width} height={h} rx={width / 2} fill={color} />
    ))}
  </g>
);

/* The window: inputs down the side, the sentence being spoken on top and the
   finished ones under it, each with its time. */
const ROWS = [
  ["00:41", 300, 0],
  ["00:36", 340, 180],
  ["00:29", 260, 0],
  ["00:22", 250, 120],
];
const TranscriptFigure = () => (
  <Figure width={720} height={320}>
    <rect x="60" y="24" width="600" height="320" rx="20" fill={PAPER} />
    <path d="M210 24 V320" stroke={LINE} strokeWidth="2" />
    <rect x="74" y="44" width="122" height="34" rx="10" fill={WASH} />
    <Glyph name="mic" x={84} y={52} size={18} />
    <Bar x={110} y={57} w={70} color={INK} />
    <Glyph name="speaker" x={84} y={94} size={18} color={MUTED} />
    <Bar x={110} y={99} w={60} />
    <Glyph name="monitor" x={84} y={134} size={18} color={MUTED} />
    <Bar x={110} y={139} w={74} />

    <circle cx="240" cy="62" r="6" fill={INK} />
    <Wave x={260} cy={62} heights={[10, 22, 14, 30, 18, 26, 12, 20, 8, 16, 24, 12, 6]} />
    <Bar x={372} y={58} w={120} color={SOFT} />
    {ROWS.map(([time, first, second], i) => {
      const y = 108 + i * 50;
      return (
        <g key={time}>
          <path d={`M230 ${y - 16} H636`} stroke={LINE} strokeWidth="1" />
          <text x="230" y={y + 8} fontFamily={MONO} fontSize="12" fill={MUTED}>{time}</text>
          <Bar x={284} y={y} w={first} color={INK} />
          {second > 0 && <Bar x={284} y={y + 16} w={second} />}
        </g>
      );
    })}
    <circle cx="612" cy="282" r="22" fill={INK} />
    <rect x="604" y="274" width="16" height="16" rx="3" fill={PAPER} />
  </Figure>
);

/* Three kinds of source, one of them chosen, all leading into Voiced. */
const SOURCES = ["mic", "speaker", "monitor"];
const InputsFigure = () => (
  <Figure>
    {SOURCES.map((name, i) => {
      const y = 50 + i * 70;
      const on = i === 0;
      return (
        <g key={name}>
          <path
            d={`M190 ${y + 30} C 250 ${y + 30}, 240 150, 300 150`}
            fill="none"
            stroke={on ? INK : SOFT}
            strokeWidth="3"
            strokeDasharray={on ? "none" : "6 6"}
          />
          <rect x="50" y={y} width="140" height="60" rx="16" fill={PAPER} stroke={on ? INK : "none"} strokeWidth="2" />
          <Glyph name={name} x={66} y={y + 16} size={28} color={on ? INK : MUTED} />
          <Bar x={108} y={y + 20} w={62} color={on ? INK : SOFT} />
          <Bar x={108} y={y + 34} w={40} />
        </g>
      );
    })}
    <rect x="300" y="90" width="130" height="120" rx="24" fill={PAPER} />
    <Wave x={322} cy={150} heights={[12, 28, 44, 24, 56, 36, 20, 48, 30, 14, 8]} step={8} width={4} />
  </Figure>
);

/* A laptop doing the work itself: the chip, the four models, and no cloud. */
const ModelsFigure = () => (
  <Figure>
    <Glyph name="cloudOff" x={384} y={18} size={44} color={SOFT} />
    <rect x="110" y="70" width="260" height="160" rx="14" fill={PAPER} stroke={INK} strokeWidth="3" />
    <rect x="80" y="232" width="320" height="14" rx="7" fill={INK} />
    <Glyph name="cpu" x={208} y={98} size={64} />
    {[0, 1, 2, 3].map((i) => (
      <rect key={i} x={140 + i * 54} y="188" width="46" height="18" rx="9" fill={i === 0 ? INK : LINE} />
    ))}
  </Figure>
);

/* Two bubbles: the sentence in black, its translation small and grey under it. */
const TranslateFigure = () => (
  <Figure>
    <rect x="50" y="46" width="330" height="96" rx="20" fill={PAPER} />
    <Bar x={74} y={70} w={250} color={INK} h={10} />
    <Bar x={74} y={88} w={170} color={INK} h={10} />
    <Bar x={74} y={112} w={220} color={SOFT} h={6} />
    <Bar x={74} y={124} w={120} color={SOFT} h={6} />
    <rect x="100" y="162" width="330" height="88" rx="20" fill={PAPER} />
    <Bar x={124} y={186} w={270} color={INK} h={10} />
    <Bar x={124} y={210} w={240} color={SOFT} h={6} />
    <Bar x={124} y={222} w={150} color={SOFT} h={6} />
  </Figure>
);

/* The phone held to speak, and the sentence arriving at a terminal prompt. */
const RelayFigure = () => (
  <Figure>
    <rect x="60" y="30" width="124" height="250" rx="26" fill={PAPER} stroke={INK} strokeWidth="3" />
    <rect x="102" y="42" width="40" height="8" rx="4" fill={INK} />
    <Bar x={78} y={70} w={80} />
    <Bar x={78} y={88} w={60} />
    <Bar x={78} y={114} w={88} color={INK} />
    <Bar x={78} y={130} w={54} color={INK} />
    <circle cx="122" cy="228" r="36" fill="none" stroke={LINE} strokeWidth="2" />
    <circle cx="122" cy="228" r="28" fill="none" stroke={SOFT} strokeWidth="2" />
    <circle cx="122" cy="228" r="20" fill={INK} />
    <Glyph name="mic" x={112} y={218} size={20} color={PAPER} />

    <path d="M196 122 C 222 70, 262 70, 284 118" fill="none" stroke={INK} strokeWidth="3" strokeDasharray="2 8" strokeLinecap="round" />
    <path d="M276 114 L286 126 L292 110" fill="none" stroke={INK} strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />

    <rect x="290" y="110" width="164" height="112" rx="10" fill={PAPER} stroke={INK} strokeWidth="3" />
    <rect x="272" y="224" width="200" height="12" rx="6" fill={INK} />
    <text x="306" y="146" fontFamily={MONO} fontSize="15" fontWeight="600" fill={MUTED}>$</text>
    <Bar x={322} y={138} w={70} color={SOFT} />
    <text x="306" y="176" fontFamily={MONO} fontSize="15" fontWeight="600" fill={INK}>$</text>
    <Bar x={322} y={168} w={96} color={INK} />
    <rect x="424" y="162" width="9" height="18" fill={INK} />
  </Figure>
);

/* A waveform with the threshold across it: the room murmurs grey under the
   line, the speech rises through it in syllables. The samples come from a
   fixed seed, so the prerendered page and the browser draw the same wave. */
const seeded = (seed) => () => {
  seed = (seed * 16807) % 2147483647;
  return (seed - 1) / 2147483646;
};
const SYLLABLES = [
  [148, 54, 9], [172, 82, 11], [196, 66, 8], [224, 96, 12],
  [252, 74, 9], [280, 104, 13], [306, 70, 8], [330, 58, 10],
];
const THRESHOLD = 40;
const SAMPLES = (() => {
  const random = seeded(318);
  const out = [];
  for (let x = 44; x <= 436; x += 3.5) {
    const room = 4 + random() * 9 + Math.sin(x / 9) * 2;
    const voice = SYLLABLES.reduce((sum, [cx, peak, spread]) =>
      sum + peak * Math.exp(-(((x - cx) / spread) ** 2)), 0);
    const half = Math.max(room, voice * (0.55 + random() * 0.45));
    out.push([x, half]);
  }
  return out;
})();
const NoiseFigure = () => (
  <Figure>
    {SAMPLES.map(([x, half]) => (
      <rect key={x} x={x - 1} y={150 - half} width="2" height={half * 2} rx="1" fill={half > THRESHOLD ? INK : SOFT} />
    ))}
    <path
      d={`M40 ${150 - THRESHOLD} H440 M40 ${150 + THRESHOLD} H440`}
      stroke={MUTED}
      strokeWidth="1.5"
      strokeDasharray="6 6"
    />
  </Figure>
);

/* Past records on the left; one opened, a sentence playing, the audio under it. */
const HistoryFigure = () => (
  <Figure>
    {[0, 1, 2].map((i) => (
      <g key={i}>
        <rect x="50" y={50 + i * 66} width="160" height="54" rx="14" fill={PAPER} stroke={i === 0 ? INK : "none"} strokeWidth="2" />
        <Bar x={68} y={66 + i * 66} w={i === 0 ? 96 : 80} color={i === 0 ? INK : SOFT} />
        <Bar x={68} y={82 + i * 66} w={56} />
      </g>
    ))}
    <rect x="230" y="50" width="200" height="210" rx="18" fill={PAPER} />
    <Bar x={250} y={72} w={140} />
    <Bar x={250} y={88} w={100} />
    <rect x="240" y="106" width="180" height="44" rx="10" fill={WASH} />
    <Bar x={250} y={118} w={150} color={INK} />
    <Bar x={250} y={134} w={110} color={INK} />
    <Bar x={250} y={166} w={130} />
    <Bar x={250} y={182} w={90} />
    <path d="M250 218 L250 238 L266 228 Z" fill={INK} />
    <Bar x={280} y={225} w={130} h={6} />
    <Bar x={280} y={225} w={58} color={INK} h={6} />
    <circle cx="338" cy="228" r="7" fill={INK} />
  </Figure>
);

export const FIGURES = [
  <TranscriptFigure />,
  <InputsFigure />,
  <ModelsFigure />,
  <TranslateFigure />,
  <RelayFigure />,
  <NoiseFigure />,
  <HistoryFigure />,
];
