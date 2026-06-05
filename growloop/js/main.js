// ============================================================
//  GrowLoop Verified Talent Network — Main JS
// ============================================================

// ── NAVBAR SCROLL ──
window.addEventListener('scroll', () => {
  const nb = document.querySelector('.navbar');
  if (nb) nb.classList.toggle('scrolled', window.scrollY > 40);
});

// ── MOBILE NAV ──
function toggleMobileNav() {
  const mn = document.getElementById('mobile-nav');
  const hb = document.querySelector('.hamburger');
  if (!mn) return;
  const open = mn.style.display === 'flex';
  mn.style.display = open ? 'none' : 'flex';
  if (hb) {
    const spans = hb.querySelectorAll('span');
    if (!open) {
      spans[0].style.transform = 'rotate(45deg) translate(5px, 5px)';
      spans[1].style.opacity = '0';
      spans[2].style.transform = 'rotate(-45deg) translate(5px, -5px)';
    } else {
      spans.forEach(s => { s.style.transform = ''; s.style.opacity = ''; });
    }
  }
}

// ── TOAST SYSTEM ──
const toastContainer = (() => {
  let c = document.querySelector('.toast-container');
  if (!c) {
    c = document.createElement('div');
    c.className = 'toast-container';
    document.body.appendChild(c);
  }
  return c;
})();

function showToast(msg, type = 'info', duration = 3500) {
  const icons = { success: '✅', error: '❌', warning: '⚠️', info: 'ℹ️' };
  const t = document.createElement('div');
  t.className = `toast ${type}`;
  t.innerHTML = `<span>${icons[type] || '🔔'}</span><span>${msg}</span>`;
  toastContainer.appendChild(t);
  requestAnimationFrame(() => { requestAnimationFrame(() => t.classList.add('show')); });
  setTimeout(() => { t.classList.remove('show'); setTimeout(() => t.remove(), 400); }, duration);
}

// ── MODAL ──
function openModal(id) {
  const m = document.getElementById(id);
  if (m) m.classList.add('open');
}
function closeModal(id) {
  const m = document.getElementById(id);
  if (m) m.classList.remove('open');
}
document.addEventListener('click', e => {
  if (e.target.classList.contains('modal-overlay')) {
    e.target.classList.remove('open');
  }
});

// ── TABS ──
function switchTab(tabGroup, tabName) {
  const panels = document.querySelectorAll(`[data-tab-group="${tabGroup}"]`);
  const buttons = document.querySelectorAll(`[data-tab-btn="${tabGroup}"]`);
  panels.forEach(p => p.classList.toggle('hidden', p.dataset.tab !== tabName));
  buttons.forEach(b => b.classList.toggle('active', b.dataset.tabTarget === tabName));
}

// ── COUNTER ANIMATION ──
function animateCounter(el, target, duration = 1500) {
  let start = 0;
  const step = target / (duration / 16);
  const timer = setInterval(() => {
    start += step;
    if (start >= target) { start = target; clearInterval(timer); }
    el.textContent = Math.floor(start).toLocaleString();
  }, 16);
}

// Trigger counters when in view
const counters = document.querySelectorAll('[data-counter]');
if (counters.length) {
  const obs = new IntersectionObserver(entries => {
    entries.forEach(e => {
      if (e.isIntersecting) {
        animateCounter(e.target, parseInt(e.target.dataset.counter));
        obs.unobserve(e.target);
      }
    });
  }, { threshold: 0.3 });
  counters.forEach(c => obs.observe(c));
}

// ── SCROLL REVEAL ──
const revealEls = document.querySelectorAll('[data-reveal]');
if (revealEls.length) {
  const revObs = new IntersectionObserver(entries => {
    entries.forEach((e, i) => {
      if (e.isIntersecting) {
        setTimeout(() => e.target.classList.add('revealed'), i * 80);
        revObs.unobserve(e.target);
      }
    });
  }, { threshold: 0.1 });
  revealEls.forEach(el => {
    el.style.opacity = '0';
    el.style.transform = 'translateY(20px)';
    el.style.transition = 'opacity 0.55s ease, transform 0.55s ease';
    el.classList.add('reveal-target');
    revObs.observe(el);
  });
}
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('.revealed').forEach(el => {
    el.style.opacity = '1';
    el.style.transform = 'none';
  });
});
// Patch revealed style
const style = document.createElement('style');
style.textContent = '.revealed { opacity: 1 !important; transform: none !important; }';
document.head.appendChild(style);

// ── FORM VALIDATION ──
function validateRequired(form) {
  let valid = true;
  form.querySelectorAll('[required]').forEach(input => {
    const err = input.parentElement.querySelector('.error-text');
    if (!input.value.trim()) {
      if (err) { err.textContent = 'This field is required'; err.classList.add('show'); }
      input.style.borderColor = '#FC8181';
      valid = false;
    } else {
      if (err) err.classList.remove('show');
      input.style.borderColor = '';
    }
  });
  return valid;
}

// ── PAYMENT SIMULATION ──
function simulatePayment(amount, onSuccess) {
  const modal = document.getElementById('payment-modal');
  if (modal) {
    document.getElementById('pay-amount').textContent = '₹' + amount;
    openModal('payment-modal');
    window._payCallback = onSuccess;
  } else {
    onSuccess();
  }
}
function confirmPayment() {
  closeModal('payment-modal');
  showToast('Payment of ' + document.getElementById('pay-amount')?.textContent + ' successful! ✅', 'success');
  setTimeout(() => { if (window._payCallback) window._payCallback(); }, 800);
}

// ── ACTIVE NAV LINK ──
const currentPage = location.pathname.split('/').pop() || 'index.html';
document.querySelectorAll('.nav-links a, .mobile-nav a').forEach(a => {
  if (a.getAttribute('href') === currentPage) a.classList.add('active');
});

// ── DASHBOARD SIDEBAR NAV ──
function dashSwitch(view) {
  document.querySelectorAll('.dash-view').forEach(v => v.classList.add('hidden'));
  document.querySelectorAll('.dash-nav-item').forEach(n => n.classList.remove('active'));
  const el = document.getElementById('dash-' + view);
  if (el) el.classList.remove('hidden');
  document.querySelectorAll('.dash-nav-item').forEach(n => {
    if (n.dataset.view === view) n.classList.add('active');
  });
  document.getElementById('dash-page-title').textContent =
    view.charAt(0).toUpperCase() + view.slice(1).replace('-', ' ');
}

// ── SCORE METER ──
function animateScoreMeter(el, score) {
  const fill = el.querySelector('.score-meter-fill');
  const num = el.querySelector('.score-meter-num');
  if (!fill || !num) return;
  setTimeout(() => {
    fill.style.strokeDashoffset = 283 - (283 * score / 100);
    animateCounter(num, score, 1200);
  }, 300);
}

// ── RECRUITER SEARCH ──
function filterCandidates() {
  const track = document.getElementById('filter-track')?.value.toLowerCase() || '';
  const rank = document.getElementById('filter-rank')?.value.toLowerCase() || '';
  const avail = document.getElementById('filter-avail')?.value.toLowerCase() || '';
  const cards = document.querySelectorAll('.candidate-card');
  let visible = 0;
  cards.forEach(card => {
    const ct = (card.dataset.track || '').toLowerCase();
    const cr = (card.dataset.rank || '').toLowerCase();
    const ca = (card.dataset.avail || '').toLowerCase();
    const show = (!track || ct.includes(track)) && (!rank || cr === rank) && (!avail || ca === avail);
    card.style.display = show ? '' : 'none';
    if (show) visible++;
  });
  const cntEl = document.getElementById('results-count');
  if (cntEl) cntEl.textContent = visible + ' candidates found';
}

// ── CAREER TRACK FEE ──
const trackFees = {
  'web-developer': 99,
  'frontend-developer': 99,
  'backend-developer': 149,
  'full-stack-developer': 199,
  'python-developer': 149,
  'cybersecurity-analyst': 249,
  'data-analyst': 199,
  'uiux-designer': 149,
};
function updateTrackFee() {
  const sel = document.getElementById('career-track');
  const feeEl = document.getElementById('track-fee');
  if (sel && feeEl) {
    const fee = trackFees[sel.value] || 0;
    feeEl.textContent = fee ? '₹' + fee : '—';
  }
}
