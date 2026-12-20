// Bagian plugin yang membaca dan mengubah desain. Jaringan ditangani ui.html.
const STORAGE_KEY = 'settings-v1';
const SUPPORTED = ['FRAME', 'GROUP', 'SECTION', 'INSTANCE', 'COMPONENT', 'TEXT'];
const GAP = 100;
const MAX_ATTACH = 5;
const MAX_ATTACH_TEXT = 20000; // karakter teks layer per lampiran
const MAX_SIDE = 1568, MAX_AREA = 1150000; // piksel; lebih besar dari ini hanya menambah token

figma.skipInvisibleInstanceChildren = true;
figma.showUI(__html__, { width: 360, height: 600, themeColors: true });

function textNodes(node) {
  return node.type === 'TEXT' ? [node] : node.findAllWithCriteria({ types: ['TEXT'] });
}

function selectedRoots() {
  return figma.currentPage.selection.filter(function (n) { return SUPPORTED.includes(n.type); });
}

function sendSelection() {
  const selection = figma.currentPage.selection;
  figma.ui.postMessage({
    type: 'selection', count: selectedRoots().length, total: selection.length,
    key: selection.map(function (n) { return n.id; }).sort().join(),
    names: selection.slice(0, MAX_ATTACH).map(function (n) { return n.name.slice(0, 80); })
  });
}

// Setiap layer dikirim sendiri agar placeholder yang sama bisa berisi teks berbeda.
function collect() {
  const roots = selectedRoots();
  const items = [];
  for (const root of roots) {
    for (const t of textNodes(root)) {
      if (t.characters.trim()) items.push({ id: t.id, layer: t.name.slice(0, 80), text: t.characters });
    }
  }
  figma.ui.postMessage({ type: 'layers', rootIds: roots.map(function (n) { return n.id; }), items: items });
}

function visibleWithin(node, root) {
  for (let n = node; n; n = n.parent) {
    if (!n.visible && n.type !== 'SECTION') return false;
    if (n.id === root.id) return true;
  }
  return true;
}

// Satu pilihan untuk chat: gambar JPG yang diperkecil dan isi teks layernya.
async function snapshot(node, budget) {
  const box = node.absoluteRenderBounds || node.absoluteBoundingBox || node;
  const scale = Math.min(2, MAX_SIDE / Math.max(box.width, box.height, 1),
    Math.sqrt(MAX_AREA / Math.max(box.width * box.height, 1)));
  const bytes = await node.exportAsync({ format: 'JPG', constraint: { type: 'SCALE', value: scale } });
  const texts = [];
  const nodes = node.type === 'TEXT' || node.findAllWithCriteria ? textNodes(node) : [];
  for (const t of nodes) {
    if (!t.characters.trim() || !visibleWithin(t, node)) continue;
    const layer = t.name.slice(0, 80);
    if (layer.length + t.characters.length > budget.left) { budget.cut = true; break; }
    budget.left -= layer.length + t.characters.length;
    texts.push({ layer: layer, text: t.characters });
  }
  return { name: node.name.slice(0, 80), image: figma.base64Encode(bytes), texts: texts };
}

// Dijalankan saat pesan chat dikirim dan pilihan aktif belum pernah dibaca.
async function attach(request) {
  const selection = figma.currentPage.selection;
  const budget = { left: MAX_ATTACH_TEXT, cut: false };
  const items = [], notes = [];
  if (selection.length > MAX_ATTACH) notes.push('Hanya ' + MAX_ATTACH + ' dari ' + selection.length + ' pilihan yang dibaca.');
  for (const node of selection.slice(0, MAX_ATTACH)) {
    try {
      items.push(await snapshot(node, budget));
    } catch (e) {
      notes.push('Tidak bisa membaca "' + node.name.slice(0, 80) + '".');
    }
  }
  if (budget.cut) notes.push('Teks layernya terlalu banyak, jadi sebagian tidak disertakan.');
  figma.ui.postMessage({ type: 'attached', request: request, items: items, note: notes.join(' ') });
}

function overlaps(a, b) {
  return a.x < b.x + b.width && a.x + a.width > b.x && a.y < b.y + b.height && a.y + a.height > b.y;
}

// Geser ke kanan sampai semua salinan tidak menimpa isi halaman yang sudah ada.
function findOffset(boxes) {
  const left = Math.min.apply(null, boxes.map(function (b) { return b.x; }));
  const right = Math.max.apply(null, boxes.map(function (b) { return b.x + b.width; }));
  const occupied = figma.currentPage.children
    .map(function (n) { return n.absoluteBoundingBox; }).filter(Boolean);
  let dx = right - left + GAP;
  let moved = true;
  while (moved) {
    moved = false;
    for (const b of boxes) {
      const target = { x: b.x + dx, y: b.y, width: b.width, height: b.height };
      for (const o of occupied) {
        if (overlaps(target, o)) {
          dx = o.x + o.width + GAP - b.x;
          target.x = b.x + dx;
          moved = true;
        }
      }
    }
  }
  return dx;
}

async function replaceText(node, text) {
  if (node.hasMissingFont) throw new Error('font tidak tersedia');
  const fonts = node.getRangeAllFontNames(0, node.characters.length);
  await Promise.all(fonts.map(figma.loadFontAsync));
  node.characters = text;
}

// Ganti satu teks; mengembalikan true jika berubah.
async function replaceItem(node, item, failed) {
  if (item.result === item.text) return false;
  try {
    if (!node || node.removed) throw new Error('layer sudah tidak ada');
    if (node.characters !== item.text) throw new Error('teks berubah saat diproses');
    await replaceText(node, item.result);
    return true;
  } catch (e) {
    failed.push({ text: item.text.slice(0, 60), reason: String((e && e.message) || e) });
    return false;
  }
}

// Pasangkan id layer asli dengan layer di salinannya.
function matchCopies(root, copy) {
  const nodes = textNodes(copy);
  const map = new Map();
  if (root.type === 'COMPONENT') {
    // Id layer instance: "I<id instance>;<id layer asli>".
    const byOriginal = new Map(nodes.map(function (n) { return [n.id.slice(n.id.indexOf(';') + 1), n]; }));
    for (const t of textNodes(root)) map.set(t.id, byOriginal.get(t.id.replace(/^I/, '')));
  } else {
    textNodes(root).forEach(function (t, i) { map.set(t.id, nodes[i]); });
  }
  return map;
}

async function duplicate(msg) {
  const found = await Promise.all(msg.rootIds.map(function (id) { return figma.getNodeByIdAsync(id); }));
  const roots = found.filter(function (n) { return n && !n.removed && n.absoluteBoundingBox; });
  if (!roots.length) throw new Error('Pilihan asli sudah tidak ada.');
  const boxes = roots.map(function (n) { return n.absoluteBoundingBox; });
  const dx = findOffset(boxes);
  const copies = [];
  const targets = new Map();
  roots.forEach(function (root, i) {
    // Komponen disalin sebagai instance agar tidak muncul komponen utama ganda.
    const copy = root.type === 'COMPONENT' ? root.createInstance() : root.clone();
    figma.currentPage.appendChild(copy);
    copy.x = boxes[i].x + dx;
    copy.y = boxes[i].y;
    copy.name = root.name + ' [' + msg.label + ']';
    copies.push(copy);
    matchCopies(root, copy).forEach(function (node, id) { targets.set(id, node); });
  });
  return { copies: copies, targets: targets };
}

async function apply(msg) {
  const made = msg.duplicate ? await duplicate(msg) : null;
  const failed = [];
  let changed = 0;
  for (const item of msg.items) {
    const node = made ? made.targets.get(item.id) : await figma.getNodeByIdAsync(item.id);
    if (await replaceItem(node, item, failed)) changed++;
  }
  if (made) {
    figma.currentPage.selection = made.copies;
    figma.viewport.scrollAndZoomIntoView(made.copies);
  }
  figma.commitUndo();
  figma.ui.postMessage({ type: 'done', changed: changed, failed: failed });
}

figma.on('selectionchange', sendSelection);
figma.on('currentpagechange', sendSelection);

figma.ui.onmessage = async function (msg) {
  try {
    if (msg.type === 'ready') {
      const settings = await figma.clientStorage.getAsync(STORAGE_KEY);
      figma.ui.postMessage({ type: 'settings', settings: settings || null });
      sendSelection();
    } else if (msg.type === 'save') {
      await figma.clientStorage.setAsync(STORAGE_KEY, msg.settings);
    } else if (msg.type === 'collect') {
      collect();
    } else if (msg.type === 'attach') {
      await attach(msg.request);
    } else if (msg.type === 'apply') {
      await apply(msg);
    }
  } catch (e) {
    figma.ui.postMessage({ type: 'error', message: String((e && e.message) || e) });
  }
};
