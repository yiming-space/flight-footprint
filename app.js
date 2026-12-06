const repository = 'yiming-space/flight-footprint';
const downloadPrefix = `https://github.com/${repository}/releases/download/`;
const releasePrefix = `https://github.com/${repository}/releases/tag/`;
function showRelease(data) {
  if (!/^\d+\.\d+\.\d+$/.test(data.version) ||
      data.apkUrl !== `${downloadPrefix}v${data.version}/app-release.apk` ||
      data.releaseUrl !== `${releasePrefix}v${data.version}`) return;
  const size = Number.isFinite(data.apkSize) ? ` · ${Math.round(data.apkSize / 1e6)} MB` : '';
  document.querySelectorAll('[data-version]').forEach(node => {
    node.textContent = `v${data.version}${size} · 通用安装包`;
  });
  document.querySelectorAll('[data-apk]').forEach(link => { link.href = data.apkUrl; });
  document.querySelectorAll('[data-release]').forEach(link => { link.href = data.releaseUrl; });
  if (typeof data.notes === 'string') document.querySelector('#notes').textContent = data.notes;
}
async function loadRelease() {
  for (const url of [`https://raw.githubusercontent.com/${repository}/main/update.json`, 'update.json']) {
    try {
      const response = await fetch(url, {signal: AbortSignal.timeout(5500)});
      if (!response.ok) continue;
      showRelease(await response.json());
      return;
    } catch {
      // Keep the bundled download available when the live manifest is unreachable.
    }
  }
}
loadRelease();

// Keep the first screen and direct anchor arrivals available immediately.
function setupScrollReveals() {
  if (!('IntersectionObserver' in window) ||
      !matchMedia('(prefers-reduced-motion: no-preference)').matches) return;

  function reveal(target) {
    target.classList.remove('awaiting-reveal');
    target.classList.add('revealed');
    observer.unobserve(target);
  }

  const observer = new IntersectionObserver(entries => {
    entries.forEach(({ target, isIntersecting }) => {
      if (isIntersecting) reveal(target);
    });
  });

  const revealTargets = document.querySelectorAll('[data-reveal]');
  const currentAnchor = () => document.getElementById(location.hash.slice(1));

  function showAnchor() {
    const anchor = currentAnchor();
    if (!anchor) return;
    revealTargets.forEach(target => {
      if (target.contains(anchor) || anchor.contains(target)) {
        target.classList.remove('awaiting-reveal', 'revealed');
        observer.unobserve(target);
      }
    });
  }

  revealTargets.forEach(target => {
    if (target.getBoundingClientRect().top < window.innerHeight) return;
    observer.observe(target);
    target.classList.add('awaiting-reveal');
    target.addEventListener('focusin', () => {
      target.classList.remove('awaiting-reveal', 'revealed');
      observer.unobserve(target);
    });
  });
  showAnchor();
  window.addEventListener('hashchange', showAnchor);
}

setupScrollReveals();

function setupHeroMotion() {
  const routes = document.querySelector('.site-atmosphere .hero-routes');
  if (!routes?.pauseAnimations) return;

  const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');

  function syncPlayback() {
    if (reducedMotion.matches || document.hidden) {
      routes.pauseAnimations();
    } else {
      routes.unpauseAnimations();
    }
  }

  reducedMotion.addEventListener('change', syncPlayback);
  document.addEventListener('visibilitychange', syncPlayback);
  syncPlayback();
}

setupHeroMotion();
