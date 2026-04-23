(() => {
  const textui = document.getElementById('textui');
  const textuiKey = document.getElementById('textuiKey');
  const textuiText = document.getElementById('textuiText');

  const notifications = document.getElementById('notifications');

  const context = document.getElementById('context');
  const contextBackdrop = document.getElementById('contextBackdrop');
  const contextTitle = document.getElementById('contextTitle');
  const contextList = document.getElementById('contextList');

  const modalBackdrop = document.getElementById('modalBackdrop');

  const progress = document.getElementById('progress');
  const progressCircle = document.getElementById('progressCircle');
  const progressPercent = document.getElementById('progressPercent');
  const progressLabel = document.getElementById('progressLabel');
  const progressHint = document.getElementById('progressHint');

  const input = document.getElementById('input');
  const inputTitle = document.getElementById('inputTitle');
  const inputBody = document.getElementById('inputBody');
  const inputCancel = document.getElementById('inputCancel');
  const inputSubmit = document.getElementById('inputSubmit');

  const skill = document.getElementById('skill');
  const skillTitle = document.getElementById('skillTitle');
  const skillInstructions = document.getElementById('skillInstructions');
  const skillZone = document.getElementById('skillZone');
  const skillMarker = document.getElementById('skillMarker');
  const skillHint = document.getElementById('skillHint');
  const skillCancel = document.getElementById('skillCancel');

  let currentContextId = null;
  let activeProgress = null;
  let activeInput = null;
  let activeSkill = null;

  function setAccent(accent) {
    if (accent) {
      document.documentElement.style.setProperty('--accent', accent);
    }

  }

  function showBackdrop() {
    modalBackdrop.classList.remove('hidden');
    modalBackdrop.setAttribute('aria-hidden', 'false');
  }

  function hideBackdrop() {
    modalBackdrop.classList.add('hidden');
    modalBackdrop.setAttribute('aria-hidden', 'true');
  }

  function closeAllModals() {
    progress.classList.add('hidden');
    progress.classList.remove('open');
    input.classList.add('hidden');
    input.classList.remove('open');
    skill.classList.add('hidden');
    skill.classList.remove('open');
    progress.setAttribute('aria-hidden', 'true');
    input.setAttribute('aria-hidden', 'true');
    skill.setAttribute('aria-hidden', 'true');
    hideBackdrop();
  }

  function progressSet(value01) {
    const total = 2 * Math.PI * 52;
    const clamped = Math.max(0, Math.min(1, value01));
    const offset = total * (1 - clamped);
    progressCircle.style.strokeDasharray = `${total}`;
    progressCircle.style.strokeDashoffset = `${offset}`;
    const pct = Math.round(clamped * 100);
    progressPercent.textContent = `${pct}%`;
  }

  function openProgress(data) {
    closeAllModals();
    showBackdrop();

    activeProgress = {
      start: performance.now(),
      duration: Math.max(1, Number(data.duration || 1000)),
      canCancel: data.canCancel !== false,
      id: data.id,
      raf: null,
    };

    setAccent(data.accent);
    progressLabel.textContent = data.label || 'Working...';
    progressHint.textContent = activeProgress.canCancel ? 'ESC to cancel' : '';
    progressSet(0);

    progress.classList.remove('hidden');
    progress.classList.add('open');
    progress.setAttribute('aria-hidden', 'false');

    const tick = (now) => {
      if (!activeProgress) return;
      const t = (now - activeProgress.start) / activeProgress.duration;
      progressSet(t);
      if (t >= 1) {
        const id = activeProgress.id;
        activeProgress = null;
        closeAllModals();
        post('r_lib:progress:done', { id, cancelled: false });
        return;
      }
      activeProgress.raf = requestAnimationFrame(tick);
    };
    activeProgress.raf = requestAnimationFrame(tick);
  }

  function cancelProgress() {
    if (!activeProgress || !activeProgress.canCancel) return false;
    const id = activeProgress.id;
    if (activeProgress.raf) cancelAnimationFrame(activeProgress.raf);
    activeProgress = null;
    closeAllModals();
    post('r_lib:progress:done', { id, cancelled: true });
    return true;
  }

  function openInput(data) {
    closeAllModals();
    showBackdrop();

    activeInput = {
      id: data.id,
      fields: Array.isArray(data.fields) ? data.fields : [],
    };

    setAccent(data.accent);
    inputTitle.textContent = data.title || 'Input';
    inputBody.innerHTML = '';

    for (const field of activeInput.fields) {
      const wrap = document.createElement('div');
      wrap.className = 'field';

      const label = document.createElement('div');
      label.className = 'field__label';
      label.textContent = field.label || field.name || '';
      wrap.appendChild(label);

      let control;
      if (field.type === 'select') {
        control = document.createElement('select');
        const opts = Array.isArray(field.options) ? field.options : [];
        for (const opt of opts) {
          const o = document.createElement('option');
          if (typeof opt === 'string' || typeof opt === 'number') {
            o.value = String(opt);
            o.textContent = String(opt);
          } else {
            o.value = String(opt.value);
            o.textContent = String(opt.label ?? opt.value);
          }
          control.appendChild(o);
        }
        if (field.default != null) {
          control.value = String(field.default);
        }
      } else {
        control = document.createElement('input');
        control.type = field.type === 'number' ? 'number' : 'text';
        if (field.placeholder) control.placeholder = field.placeholder;
        if (field.default != null) control.value = String(field.default);
        if (field.min != null) control.min = String(field.min);
        if (field.max != null) control.max = String(field.max);
      }

      control.className = 'field__control';
      control.dataset.fieldName = field.name;
      if (field.required) control.dataset.required = '1';
      wrap.appendChild(control);
      inputBody.appendChild(wrap);
    }

    input.classList.remove('hidden');
    input.classList.add('open');
    input.setAttribute('aria-hidden', 'false');

    const first = inputBody.querySelector('.field__control');
    if (first) first.focus();
  }

  function closeInput(cancelled) {
    if (!activeInput) return;
    const id = activeInput.id;
    activeInput = null;
    closeAllModals();
    post('r_lib:input:done', { id, cancelled: !!cancelled, values: null });
  }

  function submitInput() {
    if (!activeInput) return;
    const values = {};
    const controls = inputBody.querySelectorAll('.field__control');
    for (const c of controls) {
      const name = c.dataset.fieldName;
      let value = c.value;
      if (c.tagName === 'INPUT' && c.type === 'number') {
        value = value === '' ? null : Number(value);
      }

      const required = c.dataset.required === '1';
      if (required && (value === '' || value === null)) {
        c.focus();
        return;
      }
      values[name] = value;
    }

    const id = activeInput.id;
    activeInput = null;
    closeAllModals();
    post('r_lib:input:done', { id, cancelled: false, values });
  }

  function openSkill(data) {
    closeAllModals();
    showBackdrop();

    activeSkill = {
      id: data.id,
      key: (data.key || 'E').toUpperCase(),
      speed: Math.max(0.3, Number(data.speed || 1.0)),
      zoneStart: Math.max(0, Math.min(0.9, Number(data.zoneStart ?? 0.4))),
      zoneWidth: Math.max(0.05, Math.min(0.8, Number(data.zoneWidth ?? 0.18))),
      dir: 1,
      pos: 0,
      last: performance.now(),
      raf: null,
      canCancel: data.canCancel !== false,
    };

    setAccent(data.accent);
    skillTitle.textContent = data.title || 'Skillcheck';
    skillInstructions.textContent = data.instructions || 'Press the key when the marker is inside the zone';
    skillHint.textContent = `Key: ${activeSkill.key}`;

    skillZone.style.left = `${activeSkill.zoneStart * 100}%`;
    skillZone.style.width = `${activeSkill.zoneWidth * 100}%`;
    skillMarker.style.left = '0%';

    skill.classList.remove('hidden');
    skill.classList.add('open');
    skill.setAttribute('aria-hidden', 'false');

    const tick = (now) => {
      if (!activeSkill) return;
      const dt = (now - activeSkill.last) / 1000;
      activeSkill.last = now;

      activeSkill.pos += activeSkill.dir * dt * activeSkill.speed;
      if (activeSkill.pos >= 1) {
        activeSkill.pos = 1;
        activeSkill.dir = -1;
      } else if (activeSkill.pos <= 0) {
        activeSkill.pos = 0;
        activeSkill.dir = 1;
      }

      skillMarker.style.left = `${activeSkill.pos * 100}%`;
      activeSkill.raf = requestAnimationFrame(tick);
    };

    activeSkill.raf = requestAnimationFrame(tick);
  }

  function finishSkill(success, cancelled) {
    if (!activeSkill) return;
    const id = activeSkill.id;
    if (activeSkill.raf) cancelAnimationFrame(activeSkill.raf);
    activeSkill = null;
    closeAllModals();
    post('r_lib:skill:done', { id, success: !!success, cancelled: !!cancelled });
  }

  function setTextUiPosition(position, offsetY) {
    textui.classList.remove('left', 'right');
    textui.classList.add(position === 'left' ? 'left' : 'right');

    const base = 45;
    const pct = base + ((offsetY || 0) * 40);
    textui.style.top = `${Math.max(5, Math.min(95, pct))}%`;
  }

  function showTextUi(data) {
    setAccent(data.accent);
    setTextUiPosition(data.position, data.offsetY);
    textuiKey.textContent = (data.icon || data.key || 'E');
    textuiText.textContent = (data.text || '');
    textui.classList.remove('hidden');
    textui.setAttribute('aria-hidden', 'false');
  }

  function hideTextUi() {
    textui.classList.add('hidden');
    textui.setAttribute('aria-hidden', 'true');
  }

  function setNotificationsPosition(pos) {
    notifications.style.top = '';
    notifications.style.right = '';
    notifications.style.bottom = '';
    notifications.style.left = '';

    const margin = '18px';

    if (pos === 'top-left') {
      notifications.style.top = margin;
      notifications.style.left = margin;
    } else if (pos === 'bottom-right') {
      notifications.style.bottom = margin;
      notifications.style.right = margin;
    } else if (pos === 'bottom-left') {
      notifications.style.bottom = margin;
      notifications.style.left = margin;
    } else {
      notifications.style.top = margin;
      notifications.style.right = margin;
    }
  }

  function addNotification(data) {
    setNotificationsPosition(data.position);

    const el = document.createElement('div');
    el.className = `notification ${data.type || 'info'}`;

    const title = document.createElement('div');
    title.className = 'notification__title';
    title.textContent = data.title || '';

    const desc = document.createElement('div');
    desc.className = 'notification__desc';
    desc.textContent = data.description || '';

    if (title.textContent.trim().length) {
      el.appendChild(title);
    }
    el.appendChild(desc);

    notifications.prepend(el);

    const maxVisible = Number.isFinite(data.maxVisible) ? data.maxVisible : 5;
    while (notifications.children.length > maxVisible) {
      notifications.removeChild(notifications.lastChild);
    }

    const duration = Number.isFinite(data.duration) ? data.duration : 3500;
    window.setTimeout(() => {
      if (el && el.parentNode) {
        el.parentNode.removeChild(el);
      }
    }, duration);
  }

  function openContext(data) {
    currentContextId = data.id;
    contextTitle.textContent = data.title || '';

    context.style.width = `${data.widthPx || 360}px`;

    contextList.innerHTML = '';
    const options = Array.isArray(data.options) ? data.options : [];

    for (const opt of options) {
      const row = document.createElement('div');
      row.className = 'context__option';
      row.dataset.optionId = opt.id;

      if (opt.disabled) {
        row.style.opacity = '0.5';
        row.style.pointerEvents = 'none';
      }

      const left = document.createElement('div');

      const t = document.createElement('div');
      t.className = 'context__optionTitle';
      t.textContent = opt.title || '';

      left.appendChild(t);

      if (opt.description) {
        const d = document.createElement('div');
        d.className = 'context__optionDesc';
        d.textContent = opt.description;
        left.appendChild(d);
      }

      row.appendChild(left);

      row.addEventListener('click', () => {
        if (opt.disabled) {
          return;
        }
        post('r_lib:context:selected', {
          id: currentContextId,
          optionId: opt.id,
        });
      });

      contextList.appendChild(row);
    }

    context.classList.remove('hidden');
    context.classList.add('open');
    context.setAttribute('aria-hidden', 'false');
  }

  function closeContext() {
    currentContextId = null;
    context.classList.remove('open');
    context.classList.add('hidden');
    context.setAttribute('aria-hidden', 'true');
  }

  function post(name, payload) {
    fetch(`https://${GetParentResourceName()}/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(payload || {}),
    }).catch(() => {});
  }

  window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg || !msg.action) return;

    if (msg.action === 'theme:set') {
      setAccent(msg.data && msg.data.accent);
    } else if (msg.action === 'textui:show') {
      showTextUi(msg.data || {});
    } else if (msg.action === 'textui:hide') {
      hideTextUi();
    } else if (msg.action === 'notify:add') {
      addNotification(msg.data || {});
    } else if (msg.action === 'context:open') {
      openContext(msg.data || {});
    } else if (msg.action === 'context:close') {
      closeContext();
    } else if (msg.action === 'progress:open') {
      openProgress(msg.data || {});
    } else if (msg.action === 'input:open') {
      openInput(msg.data || {});
    } else if (msg.action === 'skill:open') {
      openSkill(msg.data || {});
    }
  });

  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      if (activeProgress) {
        if (cancelProgress()) return;
      }
      if (activeInput) {
        closeInput(true);
        return;
      }
      if (activeSkill && activeSkill.canCancel) {
        finishSkill(false, true);
        return;
      }
      if (!context.classList.contains('hidden')) {
        post('r_lib:context:close', {});
      }
    } else if (activeSkill && e.key && e.key.toUpperCase() === activeSkill.key) {
      const start = activeSkill.zoneStart;
      const end = activeSkill.zoneStart + activeSkill.zoneWidth;
      const success = activeSkill.pos >= start && activeSkill.pos <= end;
      finishSkill(success, false);
    }
  });

  contextBackdrop.addEventListener('click', () => {
    post('r_lib:context:close', {});
  });

  modalBackdrop.addEventListener('click', () => {
    if (activeInput) {
      closeInput(true);
    }
  });

  inputCancel.addEventListener('click', () => closeInput(true));
  inputSubmit.addEventListener('click', () => submitInput());

  input.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
      submitInput();
    }
  });

  skillCancel.addEventListener('click', () => finishSkill(false, true));
})();
