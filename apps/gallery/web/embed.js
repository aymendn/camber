if (parent !== window && new URLSearchParams(location.search).get('embed') === '1') {
  let lastHeight, update, used = document.hasFocus();
  // Flutter takes the focus when it starts, which would steal the keyboard from
  // the containing page. Wait until someone uses the example.
  const {focus} = HTMLElement.prototype;
  HTMLElement.prototype.focus = function (options) { if (used) focus.call(this, options); };
  for (const type of ['pointerdown', 'keydown', 'focus']) {
    window.addEventListener(type, () => { used = true; }, {capture: true, once: true});
  }
  const root = document.documentElement;
  const send = data => parent.postMessage(data, '*');
  window.camberEmbed = {
    listen(callback) { update = callback; },
    ready() { send({type: 'camber:ready'}); },
    report(height, passScroll) {
      root.classList.toggle('pass-scroll', passScroll);
      if (height === lastHeight) return;
      lastHeight = height;
      send({type: 'camber:height', height});
    }
  };
  window.addEventListener('message', ({source, data}) => {
    if (source !== parent || data?.type !== 'camber:theme') return;
    const {mode, accent, radius} = data;
    if (mode !== undefined && mode !== 'light' && mode !== 'dark') return;
    if (accent !== undefined && (typeof accent !== 'string' || !/^[a-f0-9]{6}$/i.test(accent))) return;
    if (radius !== undefined && (!Number.isFinite(radius) || radius < 0 || radius > 12)) return;
    update?.(mode ?? null, accent ?? null, radius ?? null);
  });
  // Let the browser chain vertical scrolling to the containing page.
  window.addEventListener('wheel', event => {
    if (root.classList.contains('pass-scroll') && Math.abs(event.deltaY) > Math.abs(event.deltaX)) {
      event.stopPropagation();
    }
  }, {capture: true, passive: true});
}
