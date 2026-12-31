(() => {
  const landing = document.querySelector('.landing');
  let lastFocus = landing;
  document.addEventListener('focusin', event => {
    if (event.target.tagName !== 'IFRAME') lastFocus = event.target;
  });
  const hero = landing.querySelector('.showcase');
  const controls = landing.querySelector('.controls');
  const code = document.querySelector('#theme-code');
  const template = code.textContent;
  const narrow = matchMedia('(max-width: 739px)');
  const theme = {type: 'camber:theme', mode: 'light', accent: '2954F5', radius: 24};
  const frames = new Map();
  const idle = window.requestIdleCallback || (fn => setTimeout(fn, 100));
  const origin = location.origin;

  function load(box) {
    if (frames.has(box)) return;
    const {page, demo} = box.dataset;
    const url = new URL('playground/', document.baseURI);
    const params = url.searchParams;
    params.set('embed', '1');
    params.set('c', page);
    if (demo) params.set('demo', demo);
    if (page === 'sheet') params.set('open', '1');
    params.set('mode', theme.mode);
    params.set('accent', theme.accent);
    params.set('radius', theme.radius);
    const frame = document.createElement('iframe');
    frame.title = box.querySelector('img').alt;
    frame.src = url.href;
    frame.inert = true;
    const launch = box.querySelector('.launch');
    const focused = launch === document.activeElement;
    box.classList.add('loading');
    box.append(frame);
    const timeout = setTimeout(() => {
      frame.remove();
      frames.delete(box);
      box.classList.remove('loading');
      launch.querySelector('span').textContent = 'Open playground';
      box.dataset.failed = 'true';
    }, 30000);
    frames.set(box, {frame, timeout, focused});
  }

  window.addEventListener('message', event => {
    if (event.origin !== origin) return;
    for (const [box, {frame, timeout, focused}] of frames) {
      if (frame.contentWindow !== event.source) continue;
      const {type, height} = event.data || {};
      if (type === 'camber:height' && box === hero && Number.isInteger(height)
          && height > 0 && height <= 2400) {
        box.style.height = height + 'px';
      }
      if (type !== 'camber:ready') return;
      clearTimeout(timeout);
      frame.contentWindow.postMessage(theme, origin);
      frame.inert = false;
      box.classList.replace('loading', 'live');
      // Flutter may focus its view while the browser is still loading it.
      if (!focused && document.activeElement === frame) {
        lastFocus.focus({preventScroll: true});
      } else if (focused && document.activeElement === document.body) {
        frame.focus({preventScroll: true});
      }
    }
  });

  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      idle(() => {
        const box = entry.target;
        const bounds = box.getBoundingClientRect();
        if (bounds.top > innerHeight + 160 || bounds.bottom < -160) return;
        observer.unobserve(box);
        if (!narrow.matches && !navigator.connection?.saveData) load(box);
      }, {timeout: 1500});
    }
  }, {rootMargin: '160px'});

  for (const box of landing.querySelectorAll('.example')) {
    observer.observe(box);
    box.querySelector('.launch').addEventListener('click', event => {
      if (box.dataset.failed) return;
      event.preventDefault();
      load(box);
    });
  }

  function update() {
    const dark = theme.mode === 'dark';
    landing.classList.toggle('dark', dark);
    for (const box of landing.querySelectorAll('.example:not(.live)')) {
      box.querySelector('img').src = box.dataset.page + '-' + theme.mode + '.webp';
      for (const source of box.querySelectorAll('source')) {
        source.srcset = source.srcset.replace(/(light|dark)\.webp$/, theme.mode + '.webp');
      }
    }
    code.textContent = template.replace('.light', '.' + theme.mode)
      .replace('2954F5', theme.accent).replace('radius: 24', 'radius: ' + theme.radius);
    document.querySelector('#amount').textContent = theme.radius;
    if (!hero.dataset.failed) load(hero);
    for (const {frame} of frames.values()) frame.contentWindow.postMessage(theme, origin);
  }

  controls.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (!button) return;
    const key = button.dataset.accent ? 'accent' : 'mode';
    theme[key] = button.dataset[key];
    for (const peer of button.parentElement.children) {
      peer.setAttribute('aria-pressed', String(peer === button));
    }
    update();
  });
  controls.querySelector('input').addEventListener('input', event => {
    theme.radius = event.target.valueAsNumber;
    update();
  });
})();
