const find = selector => document.querySelector(selector);
const pages = [...document.querySelectorAll('article')];
const links = [...document.querySelectorAll('nav a')];
const dialog = find('dialog');
let current = 0;

function showPage() {
  const match = links.findIndex(link => link.hash === location.hash);
  current = Math.max(0, match);
  pages.forEach((page, i) => {
    page.hidden = i !== current;
    links[i].setAttribute('aria-current', i === current ? 'page' : 'false');
  });
  document.title = pages[current].querySelector('h1').textContent + ' · Swift Language Tour';
  find('output').textContent = links[current].hash.slice(1) + ' / ' + pages.length;
  find('progress').max = pages.length;
  find('progress').value = current + 1;
  find('#prev').disabled = current === 0;
  find('#next').disabled = current === pages.length - 1;
  find('main').scrollTop = 0;
  pages[current].querySelector('section pre').scrollLeft = 0;
}

function go(index) {
  if (links[index]) location.hash = links[index].hash;
}
find('#next').onclick = () => go(current + 1);
find('#prev').onclick = () => go(current - 1);
find('#menu').onclick = () => {
  dialog.showModal();
  links[current].focus();
  links[current].scrollIntoView({block: 'center'});
};
find('dialog button').onclick = () => dialog.close();
dialog.onclick = event => {
  if (event.target === dialog || event.target.closest('a')) dialog.close();
};
const full = find('#full');
full.hidden = !document.fullscreenEnabled;
full.onclick = async () => {
  try {
    if (document.fullscreenElement) await document.exitFullscreen();
    else await document.documentElement.requestFullscreen();
  } catch {
    full.hidden = true;
  }
};
window.addEventListener('keydown', event => {
  if (dialog.open || event.metaKey || event.ctrlKey || event.altKey || event.shiftKey) return;
  switch (event.key) {
    case 'ArrowRight': go(current + 1); break;
    case 'ArrowLeft': go(current - 1); break;
    case 'Home': go(0); break;
    case 'End': go(pages.length - 1); break;
    case 'f': full.click(); break;
    default: return;
  }
  event.preventDefault();
});
window.addEventListener('hashchange', showPage);
showPage();
