const $ = s => document.querySelector(s)
const frame = $('iframe')
function sync() {
  applyTheme()
  frame?.contentWindow.postMessage({
    type:'camber:theme', mode:root.dataset.mode
  }, location.origin)
}
if (frame) {
  addEventListener('message', e => {
    if (e.source !== frame.contentWindow || e.origin !== location.origin) return
    const {type,height} = e.data || {}
    if (type === 'camber:ready') {
      frame.parentNode.classList.add('ready')
      sync()
    }
    if (type === 'camber:height' && Number.isFinite(height) && height > 0)
      frame.style.height = Math.ceil(height) + 'px'
  })
  frame.src = frame.dataset.url + '&mode=' + root.dataset.mode
}
system.onchange = sync
$('#theme').onclick = () => {
  preference = root.dataset.mode === 'dark' ? 'light' : 'dark'
  try { localStorage.setItem('camber-docs',preference) } catch {}
  sync()
}
const menu = $('#menu'), nav = $('#nav')
function toggle(open) {
  nav.classList.toggle('open',open)
  menu.setAttribute('aria-expanded',open)
  $('main').inert = open
  if (open) (nav.querySelector('[aria-current]') || nav.querySelector('a')).focus()
}
menu.onclick = () => toggle(!nav.classList.contains('open'))
matchMedia('(max-width: 760px)').onchange = () => toggle(false)
const active = nav.querySelector('[aria-current]')
if (active && active.offsetTop > nav.clientHeight - 60)
  nav.scrollTop = active.offsetTop - nav.clientHeight/2

async function copy(text, label, done = 'Copied') {
  const idle = label.dataset.idle ??= label.textContent
  try {
    // Safari only allows a delayed write when it receives the promise itself.
    if (typeof text === 'string') await navigator.clipboard.writeText(text)
    else await navigator.clipboard.write([new ClipboardItem({'text/plain': text})])
    label.textContent = done
  } catch { label.textContent = 'Copy failed' }
  clearTimeout(label.timer)
  label.timer = setTimeout(() => label.textContent = idle,1600)
}
for (const button of document.querySelectorAll('.code button'))
  button.onclick = () => copy(button.previousSibling.textContent,button)

const page = $('.copy')
if (page) {
  const more = $('.more'), label = page.querySelector('[aria-live]')
  const items = [...page.querySelectorAll('[role=menuitem]')]
  const isOpen = () => more.getAttribute('aria-expanded') === 'true'
  const expand = open => more.setAttribute('aria-expanded',open)
  async function markdown() {
    const response = await fetch(page.dataset.md)
    if (!response.ok) throw Error(response.status)
    return new Blob([await response.text()],{type:'text/plain'})
  }
  more.onclick = e => {
    expand(!isOpen())
    // Keyboard activation reports no click count.
    if (isOpen() && !e.detail) items[0].focus()
  }
  for (const button of page.querySelectorAll('[data-copy]')) {
    button.onclick = () => {
      if (button.dataset.copy === 'md') copy(markdown(),label)
      else copy(new URL(page.dataset.url,document.baseURI).href,label,'Link copied')
      if (items.includes(button)) more.focus()
      expand(false)
    }
  }
  for (const link of page.querySelectorAll('a')) link.onclick = () => expand(false)
  page.onkeydown = e => {
    if (e.key === 'Escape' && isOpen()) {
      expand(false)
      more.focus()
    }
    const i = items.indexOf(document.activeElement), last = items.length - 1
    const to = {
      ArrowDown:i < last ? i + 1 : 0, ArrowUp:i > 0 ? i - 1 : last, Home:0, End:last
    }[e.key]
    if (to === undefined || (i < 0 && document.activeElement !== more)) return
    e.preventDefault()
    expand(true)
    items[to].focus()
  }
  page.addEventListener('focusout', e => {
    if (e.relatedTarget && !page.contains(e.relatedTarget)) expand(false)
  })
  addEventListener('pointerdown', e => { if (!page.contains(e.target)) expand(false) })
  // Clicking an example only blurs this window. Loading one does too, so check
  // where the pointer is.
  addEventListener('blur', () => { if (frame?.matches(':hover')) expand(false) })
}

const still = matchMedia('(prefers-reduced-motion: reduce)')
for (const details of document.querySelectorAll('details')) {
  const [summary, body] = details.children
  let motion
  summary.onclick = e => {
    e.preventDefault()
    // A click halfway through reverses from the current height.
    const opening = !details.open || details.classList.contains('closing')
    const from = {
      height:(details.open ? body.offsetHeight : 0) + 'px',
      opacity:details.open ? getComputedStyle(body).opacity : 0
    }
    motion?.cancel()
    details.open = true
    details.classList.toggle('closing',!opening)
    const to = {height:(opening ? body.offsetHeight : 0) + 'px',opacity:+opening}
    motion = body.animate([from,to],{
      duration:still.matches ? 0 : 320, easing:'cubic-bezier(.32,.72,0,1)', fill:'forwards'
    })
    motion.onfinish = () => {
      details.open = opening
      details.classList.remove('closing')
      motion.cancel()
    }
  }
}
function reveal() {
  const target = document.getElementById(location.hash.slice(1))
  if (target?.localName === 'details') target.open = true
}
addEventListener('hashchange',reveal)
reveal()

const dialog = $('dialog'), input = $('input'), results = $('#results')
let index, cursor
function select(i) {
  const items = results.querySelectorAll('a')
  if (!items.length) return
  cursor = (i + items.length) % items.length
  items.forEach((a,j) => a.classList.toggle('current',j === cursor))
  items[cursor].scrollIntoView({block:'nearest'})
  input.setAttribute('aria-activedescendant',items[cursor].id)
}
input.oninput = () => {
  const query = input.value.toLowerCase().trim()
  results.replaceChildren()
  for (const [title,path] of index || []) {
    if (query ? !title.toLowerCase().includes(query) : path.includes('#')) continue
    const a = document.createElement('a')
    a.href = path
    a.id = 'result-' + results.childElementCount
    a.textContent = title
    a.onclick = () => dialog.close()
    a.onfocus = () => select(+a.id.slice(7))
    results.append(a)
  }
  if (!results.firstChild) results.textContent = 'No results'
  select(0)
}
$('#find').onclick = async () => {
  toggle(false)
  dialog.showModal()
  input.value = ''
  input.focus()
  try {
    index ??= await (await fetch('docs/search.json')).json()
    input.oninput()
  } catch { results.textContent = 'Could not load search.' }
}
dialog.onclick = e => { if (e.target === dialog) dialog.close() }
document.onkeydown = e => {
  if (dialog.open) {
    if (['ArrowDown','ArrowUp'].includes(e.key)) {
      e.preventDefault()
      select(cursor + (e.key === 'ArrowDown' ? 1 : -1))
      input.focus()
    } else if (e.key === 'Enter' && e.target === input) {
      $('#results .current')?.click()
    }
  } else if (e.key === '/' || ((e.metaKey || e.ctrlKey) && e.key === 'k')) {
    e.preventDefault()
    $('#find').click()
  } else if (e.key === 'Escape' && nav.classList.contains('open')) {
    toggle(false)
    menu.focus()
  }
}
