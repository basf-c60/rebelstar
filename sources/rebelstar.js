(function () {
  var b = document.querySelector('header.site a.brand'); if (!b) return;
  var base = b.getAttribute('href').replace(/index\.html$/, '');
  /* name, page, and any other pages that belong under the same name */
  var L = [['Start','index.html'],['Overview','pages/overview.html'],['Objects','pages/objects.html'],['Units','pages/units.html'],
           ['Terrain','pages/terrain.html'],['Combat','pages/combat.html'],['Computer player','pages/ai.html'],['How to win','pages/strategy.html'],
           ['2 Players','pages/two.html',['twodiff.html','twogames.html','labels.html']],
           ['Bugs','reference/bugs.html'],['Trivia','reference/trivia.html'],['Routines','maps/routines.html']];
  var n = document.querySelector('header.site nav'); var here = location.pathname.split('/').pop() || 'index.html';
  L.forEach(function (x) {
    var a = document.createElement('a'); a.href = base + x[1]; a.textContent = x[0];
    if (x[1].split('/').pop() === here) a.setAttribute('aria-current', 'page');
    else if (x[2] && x[2].indexOf(here) >= 0) a.setAttribute('aria-current', 'true');
    n.appendChild(a);
  });
  /* the headings of long tables stop just below the bar, however many lines it takes */
  var bar = document.querySelector('header.site');
  function set() { document.documentElement.style.setProperty('--bar-height', bar.offsetHeight + 'px'); }
  set(); window.addEventListener('resize', set);
})();
