// Words that change with the language come from <body data-…>.
var text = document.body.dataset;

// Language: one folder each. The bare address opens in the reader's language;
// a language chosen here (?lang=…) always wins.
(function () {
  var folders = { pt: '', en: 'en/', es: 'es/' };
  var select = document.getElementById('lang'), root = document.body.dataset.root;
  var here = document.documentElement.lang.slice(0, 2);
  var browser = (navigator.language || 'pt').slice(0, 2);

  if (here === 'pt' && browser !== 'pt' && !new URLSearchParams(location.search).has('lang')) {
    location.replace(root + (browser === 'es' ? folders.es : folders.en) + location.hash);
    return;
  }
  select.addEventListener('change', function () {
    location.href = root + folders[select.value] + '?lang=' + select.value + location.hash;
  });
  // Coming back with the browser's Back button: show this page's language again.
  window.addEventListener('pageshow', function () { select.value = here; });
})();

// Tema: segue o sistema por padrão; o botão alterna e lembra a escolha (se o navegador permitir).
(function () {
  var root = document.documentElement, btn = document.getElementById('theme');
  var mq = window.matchMedia('(prefers-color-scheme: dark)');
  function current() { return root.getAttribute('data-theme') || (mq.matches ? 'dark' : 'light'); }
  function label() { btn.textContent = current() === 'dark' ? text.light : text.dark; }
  try { var s = localStorage.getItem('theme'); if (s) root.setAttribute('data-theme', s); } catch (e) {}
  label();
  btn.addEventListener('click', function () {
    var next = current() === 'dark' ? 'light' : 'dark';
    root.setAttribute('data-theme', next);
    try { localStorage.setItem('theme', next); } catch (e) {}
    label();
  });
})();

// Sintonizador: a agulha acompanha a rolagem; cada marca grande é uma seção.
(function () {
  var tuner = document.getElementById('tuner'), stopsBox = document.getElementById('stops'),
      needle = document.getElementById('needle'), readout = document.getElementById('readout');
  var sections = Array.prototype.slice.call(document.querySelectorAll('main section'));
  var stops = [], maxScroll = 1, ticking = false;

  sections.forEach(function (s, i) {
    var a = document.createElement('a');
    a.className = 'stop'; a.href = '#' + s.id;
    a.setAttribute('aria-label', text.section + ' ' + (i + 1) + ': ' + s.dataset.name);
    a.title = s.dataset.name;
    stopsBox.appendChild(a); stops.push(a);
  });

  function layout() {
    maxScroll = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
    sections.forEach(function (s, i) {
      var top = s.getBoundingClientRect().top + window.scrollY - 130;
      stops[i].style.left = Math.min(98, Math.max(2, top / maxScroll * 100)) + '%';
    });
    update();
  }

  function update() {
    ticking = false;
    var y = window.scrollY, w = tuner.clientWidth;
    needle.style.transform = 'translateX(' + (Math.min(1, Math.max(0, y / maxScroll)) * w) + 'px)';
    var active = -1;
    sections.forEach(function (s, i) { if (s.getBoundingClientRect().top <= 170) active = i; });
    stops.forEach(function (a, i) { a.classList.toggle('on', i === active); });
    readout.innerHTML = active < 0 ? text.home
      : '<b>' + text.section + ' ' + (active + 1) + '</b> · ' + sections[active].querySelector('h2').textContent;
  }

  window.addEventListener('scroll', function () { if (!ticking) { ticking = true; requestAnimationFrame(update); } }, { passive: true });
  window.addEventListener('resize', layout);
  window.addEventListener('load', layout);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(layout);
  layout();
})();
