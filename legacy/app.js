/* ==========================================================================
   J. HENCE & CO. — Shared Application Script
   ========================================================================== */

(function () {
  'use strict';

  // ===== LOADER =====
  window.addEventListener('load', () => {
    setTimeout(() => document.getElementById('loader').classList.add('hidden'), 600);
  });

  // ===== NAV — scroll state =====
  window.addEventListener('scroll', () => {
    document.getElementById('nav').classList.toggle('scrolled', window.scrollY > 60);
  }, { passive: true });

  // ===== MOBILE NAV =====
  const ham = document.getElementById('hamburger');
  const mob = document.getElementById('mobileNav');
  let menuOpen = false;

  ham.addEventListener('click', () => {
    menuOpen = !menuOpen;
    mob.classList.toggle('open', menuOpen);
    ham.children[0].style.transform = menuOpen ? 'rotate(45deg) translate(4px,4px)' : '';
    ham.children[1].style.opacity = menuOpen ? '0' : '1';
    ham.children[2].style.transform = menuOpen ? 'rotate(-45deg) translate(4px,-4px)' : '';
  });

  document.querySelectorAll('.mob-link').forEach(l => l.addEventListener('click', () => {
    menuOpen = false;
    mob.classList.remove('open');
    ham.children[0].style.transform = '';
    ham.children[1].style.opacity = '1';
    ham.children[2].style.transform = '';
  }));

  // ===== SERVICES DROPDOWN — accessible click/keyboard toggle =====
  document.querySelectorAll('.nav-dropdown').forEach(dropdown => {
    const trigger = dropdown.querySelector('.nav-dropdown-trigger');
    const menu = dropdown.querySelector('.nav-dropdown-menu');
    let isOpen = false;

    trigger.setAttribute('aria-expanded', 'false');
    trigger.setAttribute('aria-haspopup', 'true');

    function openDropdown() {
      isOpen = true;
      dropdown.classList.add('open');
      trigger.setAttribute('aria-expanded', 'true');
    }

    function closeDropdown() {
      isOpen = false;
      dropdown.classList.remove('open');
      trigger.setAttribute('aria-expanded', 'false');
    }

    // Click toggle (works for both touch and mouse)
    trigger.addEventListener('click', e => {
      e.preventDefault();
      e.stopPropagation();
      if (isOpen) closeDropdown();
      else openDropdown();
    });

    // Keyboard: Enter/Space to toggle, Escape to close
    trigger.addEventListener('keydown', e => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        if (isOpen) closeDropdown();
        else openDropdown();
      }
      if (e.key === 'Escape' && isOpen) {
        closeDropdown();
        trigger.focus();
      }
    });

    // Close when clicking outside
    document.addEventListener('click', e => {
      if (isOpen && !dropdown.contains(e.target)) closeDropdown();
    });

    // Close on Escape from anywhere
    document.addEventListener('keydown', e => {
      if (e.key === 'Escape' && isOpen) closeDropdown();
    });
  });

  // ===== SCROLL REVEALS =====
  const obs = new IntersectionObserver(entries => {
    entries.forEach(e => {
      if (e.isIntersecting) {
        e.target.classList.add('visible');
        obs.unobserve(e.target);
      }
    });
  }, { threshold: 0.12, rootMargin: '0px 0px -50px 0px' });
  document.querySelectorAll('.reveal').forEach(el => obs.observe(el));

  // ===== SERVICE CARD GLOW (index only) =====
  document.querySelectorAll('.service-card').forEach(c => {
    c.addEventListener('mousemove', e => {
      const r = c.getBoundingClientRect();
      c.style.setProperty('--mx', ((e.clientX - r.left) / r.width * 100) + '%');
      c.style.setProperty('--my', ((e.clientY - r.top) / r.height * 100) + '%');
    });
  });

  // ===== FAQ ACCORDION (faqs page only) =====
  document.querySelectorAll('.faq-question').forEach(btn => {
    btn.addEventListener('click', () => {
      const item = btn.parentElement;
      const wasOpen = item.classList.contains('open');
      document.querySelectorAll('.faq-item.open').forEach(i => i.classList.remove('open'));
      if (!wasOpen) item.classList.add('open');
    });
  });

  // ===== BACK TO TOP =====
  const btt = document.getElementById('backToTop');
  if (btt) btt.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));

  // ===== CONTACT FORM — Formspree =====
  const form = document.getElementById('contactForm');
  if (form) {
    form.removeAttribute('onsubmit');

    form.addEventListener('submit', async e => {
      e.preventDefault();
      const btn = form.querySelector('button[type="submit"]');
      const originalHTML = btn.innerHTML;
      btn.disabled = true;
      btn.innerHTML = 'Sending\u2026';

      try {
        const res = await fetch('https://formspree.io/f/mlgprkbg', {
          method: 'POST',
          body: new FormData(form),
          headers: { Accept: 'application/json' }
        });

        if (res.ok) {
          form.innerHTML =
            '<div class="form-success">' +
            '<h3>Thank you.</h3>' +
            '<p>Your inquiry has been received. We will be in touch shortly.</p>' +
            '</div>';
        } else {
          throw new Error('Submission failed');
        }
      } catch {
        btn.disabled = false;
        btn.innerHTML = originalHTML;
        alert('Something went wrong. Please try again or email us directly.');
      }
    });
  }
})();
