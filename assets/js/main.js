// Vasudha Bank - small site script.
// Page content and navigation links are plain HTML so the bot console's
// URL scraper can read everything without running JavaScript.

(function () {
  // Mobile menu toggle
  var toggle = document.querySelector('.nav-toggle');
  var nav = document.getElementById('site-nav');
  if (toggle && nav) {
    toggle.addEventListener('click', function () {
      var open = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
  }

  // Highlight the current page in the main navigation
  var current = window.location.pathname.split('/').pop() || 'index.html';
  var links = document.querySelectorAll('.site-nav a');
  for (var i = 0; i < links.length; i++) {
    if (links[i].getAttribute('href') === current) {
      links[i].setAttribute('aria-current', 'page');
    }
  }
})();

// The chatbot embed code lives in _partials/footer.html (run build.ps1 after editing it).
