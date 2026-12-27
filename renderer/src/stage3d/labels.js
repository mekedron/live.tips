/** The paper labels on vessels: pictures without words, so nothing has to be translated. */
const CREAM = '#efe2c4', RED = '#b33a2c';

/** Half way around the tin, mirrored at its back: a sun with a star, between two cream bands. */
export function paintTinLabel(g, w, h) {
  const x = w / 2, y = h / 2;
  g.fillStyle = '#1f5a6e';
  g.fillRect(0, 0, w, h);
  g.fillStyle = '#17475a';
  for (let i = 0; i < 28; i += 2) {
    g.beginPath(); g.moveTo(x, y); g.arc(x, y, w, (i / 28) * 6.2832, ((i + 1) / 28) * 6.2832); g.fill();
  }
  // the picture bends around the tin, so it is painted a little narrow
  g.save(); g.translate(x, y); g.scale((w / h) * (0.69 / (Math.PI * 0.88)), 1);
  g.fillStyle = CREAM; g.beginPath(); g.arc(0, 0, h * 0.32, 0, 7); g.fill();
  g.strokeStyle = RED; g.lineWidth = h * 0.02; g.beginPath(); g.arc(0, 0, h * 0.28, 0, 7); g.stroke();
  g.fillStyle = RED; g.beginPath();
  for (let i = 0; i < 10; i++) {
    const a = -Math.PI / 2 + (i * Math.PI) / 5, r = h * (i % 2 ? 0.095 : 0.235);
    g.lineTo(Math.cos(a) * r, Math.sin(a) * r);
  }
  g.fill(); g.restore();
  for (const [a, b, c] of [[0, 0.1, CREAM], [0.1, 0.135, RED], [0.865, 0.9, RED], [0.9, 1, CREAM]]) { g.fillStyle = c; g.fillRect(0, a * h, w, (b - a) * h + 1); }
}

/** On the pickle jar: two gherkins and a sprig of dill. */
export function paintPickleLabel(g, w, h) {
  g.fillStyle = CREAM;
  g.fillRect(0, 0, w, h);
  g.strokeStyle = '#2f6b46'; g.lineWidth = h * 0.03;
  g.strokeRect(h * 0.05, h * 0.05, w - h * 0.1, h * 0.9);
  for (const [x, y, a, c] of [[0.42, 0.42, -0.25, '#4f8a3c'], [0.56, 0.62, -0.1, '#3c7434']]) {
    g.save(); g.translate(w * x, h * y); g.rotate(a);
    g.fillStyle = c; g.beginPath(); g.ellipse(0, 0, w * 0.27, h * 0.135, 0, 0, 7); g.fill();
    g.fillStyle = 'rgba(225,240,170,0.75)';
    for (let i = 0; i < 9; i++) { g.beginPath(); g.arc(w * (-0.2 + i * 0.05), h * (i % 2 ? -0.045 : 0.04), h * 0.014, 0, 7); g.fill(); }
    g.restore();
  }
  g.strokeStyle = '#5c8f4a'; g.lineWidth = h * 0.014;
  for (let i = -4; i <= 4; i++) { g.beginPath(); g.moveTo(w * 0.83, h * 0.8); g.lineTo(w * (0.83 + i * 0.022), h * (0.30 + Math.abs(i) * 0.035)); g.stroke(); }
}
