// Background worker for city-alpha-cache.mjs (Mark, 29 Nov 2026: ?perf=2 showed getImageData taking
// 250-900 ms on iPhone). Reads a painting's outline here, off the main thread, at a quarter of its
// drawn size, so walking never waits for the graphics chip.
self.onmessage = async e => {
  const {id, url, width, height} = e.data;
  try {
    const response = await fetch(url);
    if (!response.ok) throw new Error('fetch ' + response.status);
    const bitmap = await createImageBitmap(await response.blob(), {resizeWidth: width, resizeHeight: height, resizeQuality: 'low'});
    const canvas = new OffscreenCanvas(width, height), g = canvas.getContext('2d', {willReadFrequently: true});
    g.drawImage(bitmap, 0, 0, width, height);
    bitmap.close?.();
    const rgba = g.getImageData(0, 0, width, height).data, alpha = new Uint8Array(width * height);
    for (let i = 0; i < alpha.length; i++) alpha[i] = rgba[i * 4 + 3];
    self.postMessage({id, alpha}, [alpha.buffer]);
  } catch (error) {
    self.postMessage({id, error: String(error && error.message || error)});
  }
};
