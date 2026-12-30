/// Server-rendered tip page. Two invariants keep it XSS-proof:
/// 1. markup is built with the html`` tagged template, which escapes every
///    ${value} by construction — the only unescaped holes are raw() (static
///    CSS/JS, never fan input);
/// 2. the single inline <script> is a static constant — no template holes —
///    so its CSP hash is stable. Page data reaches the script only via the
///    escaped data-* attributes on <main>.
///
/// The fan-facing flow is a linear stepper (no modals): a progress bar under
/// the tabs drives Back. Tip = [amount+method] → [details]; Song requests =
/// [pick a song] → [votes+method] → [details]. Card/Stripe skips straight out.

import { createHash } from "node:crypto";
import { bareMethodUrl } from "./deeplinks";
import { html, raw, SafeHtml } from "./html";
import { methodCurrency, TIP_METHODS } from "./methods";
import { amountBounds, escapeHtml, usualAmounts, ZERO_DECIMAL } from "./validate";
import type { JarProfile, RequestsConfig, RequestsLive, RequestSong, StripeLinkCurrency, SuggestedAmounts } from "./types";

/** Static — never interpolate into this string (it is hashed for CSP). */
const INLINE_SCRIPT = `(function () {
  var main = document.querySelector('main');
  function id(x) { return document.getElementById(x); }
  function show(el) { if (el) el.removeAttribute('hidden'); }
  function hide(el) { if (el) el.setAttribute('hidden', ''); }
  function isDesktop() { return window.matchMedia('(min-width: 768px)').matches; }
  function plain(minor, p) {
    var v = minor / p.factor;
    return p.factor === 1 || v === Math.round(v) ? String(v) : v.toFixed(2);
  }
  // Spaces make a long amount readable. No line breaks inside an amount.
  function money(minor, p) {
    var num = plain(minor, p);
    if (minor / p.factor >= 10000) num = num.replace(/\\B(?=(\\d{3})+(?!\\d))/g, '\\u00a0');
    return p.symLeads ? p.sym + num : num + '\\u00a0' + p.sym;
  }

  // What is on offer right now. The server sends the same shapes again with
  // every answer to /queue, and apply() puts them in place of these.
  var methods = JSON.parse(main.getAttribute('data-methods'));
  var reqAttr = main.getAttribute('data-requests');
  var req = reqAttr ? JSON.parse(reqAttr) : null;

  var card = main.querySelector('.card');
  var tabsEl = main.querySelector('.tabs');
  var tabTip = id('tab-tip');
  var tabReq = id('tab-requests');
  var progressEl = id('progress');
  var progSegs = id('prog-segs');
  var progBack = id('prog-back');

  var detailsEl = id('s-details');
  var form = detailsEl;
  var amountEl = id('f-amount');
  var chipsEl = id('f-chips');
  var symPre = id('f-sym-pre');
  var symPost = id('f-sym-post');
  var ctaEl = id('tip-cta');
  var tipErrEl = id('tip-error');
  var methodListEl = id('method-list');
  var methodInput = id('f-method');
  var titleEl = id('f-title');
  var submitEl = id('f-submit');
  var errEl = id('f-error');
  var fallbackEl = id('f-fallback');
  var successEl = id('success');

  // Every step section, and the ordered flows over them. The details step only
  // exists when a relay method does (card/Stripe never collects a name here).
  var ALL = ['s-tip', 's-songs', 's-votes', 's-details'];
  var hasDetails = !!detailsEl;
  var STEPS = {
    tip: hasDetails ? ['s-tip', 's-details'] : ['s-tip'],
    request: hasDetails ? ['s-songs', 's-votes', 's-details'] : ['s-songs', 's-votes']
  };
  var flow = 'tip';
  var stepIdx = 0;

  var current = null;    // pricing of the selected tip method
  var currentKey = null; // 'card' | 'revolut' | 'mobilepay' | 'monzo'
  var currentLabel = ''; // its name
  var appLabel = '';     // what the form opens, for a tip or for a song
  var isCard = false;
  var changes = { gone: {} }; // what paintChanges() tells the fan
  var mode = 'tip';      // 'tip' | 'request'
  var reqSong = null;
  var votes = 1;
  var sent = null;       // the tip or song the fan has not been thanked for yet
  var spent = false;     // the verification went out with it: it is good for one
  var thankedFor;        // the song that the thank-you is for
  var afterThanks = '';  // what to tell the fan after 'Done'
  var opened = 0;        // how many forms the fan has opened
  var sending = null;    // the form that waits for its answer: { form, isReq }
  var paintSuccessQueue, applyRequests; // setUpRequests() sets them
  var told = false;      // the fan sees a message from tell()
  var toldAt = 0;
  var movedAt = 0;       // when the tab bar pushed the page down

  function each(list, fn) { Array.prototype.forEach.call(list, fn); }
  function visible(el) { return !!el && !el.closest('[hidden]'); }
  function tell(el, text) {
    if (!el) return;
    if (el === tipErrEl) { changes.note = text; paintChanges(); }
    else { el.textContent = text; show(el); }
    noticed(el);
  }
  // The artist took the card off a page that has no form for anything else.
  // Only a new page can offer what there is now.
  function outdated() { return !!currentKey && !methods[currentKey]; }
  function noticed(el) {
    if (!visible(el)) return;
    told = true;
    toldAt = Date.now();
  }
  // The message under the button of the tip step. It is built from everything
  // that changed since the fan last tapped the button:
  //   gone: payment methods that went away, closed: the song requests did,
  //   currency: it is another one, reset: and with it the amount,
  //   card: Stripe no longer gets the amount, note: any other text.
  function paintChanges() {
    if (!tipErrEl) return;
    var text = [];
    Object.keys(changes.gone).forEach(function (k) {
      if (!methods[k]) text.push(changes.gone[k] + ' is no longer available here.');
    });
    if (outdated()) text.push('Please reload this page to see how you can pay.');
    else if (text.length && !changes.currency) text.push('Check how you pay before you continue.');
    if (changes.closed) text.push('Song requests just closed.' + (outdated() ? '' : ' You can still send a regular tip.'));
    if (changes.currency) text.push('The currency is now ' + current.code + '.');
    if (changes.reset) text.push('The amount changed to ' + money(readAmount(), current) + '.');
    if (changes.card && isCard && cardAmount() === null) {
      text.push('You now enter the amount on the payment page. Check the currency there before you pay.');
    }
    if (changes.note) text.push(changes.note);
    text = text.join(' ');
    if (tipErrEl.textContent !== text) tipErrEl.textContent = text;
    (text ? show : hide)(tipErrEl);
  }
  // A tap this soon after a notice was meant for what stood there before: a
  // double tap, or a price that changed under the finger.
  function unread() { return Date.now() - toldAt < 1000; }
  // The same for a page that has just moved, where any button can be under the
  // finger by now.
  main.addEventListener('click', function (ev) {
    if (Date.now() - movedAt >= 1000) return;
    ev.preventDefault();
    ev.stopPropagation();
  }, true);
  function span(className) {
    var el = document.createElement('span');
    el.className = className;
    return el;
  }
  // Makes the rows of a payment method list match [rows]. A new row gets
  // [onClick], the ones from the server already have it.
  function syncMethodRows(listEl, attr, rows, onClick) {
    var old = {};
    each(listEl.querySelectorAll('.method'), function (b) { old[b.getAttribute(attr)] = b; });
    rows.forEach(function (r) {
      var b = old[r.key];
      delete old[r.key];
      if (!b) {
        b = document.createElement('button');
        b.type = 'button';
        b.className = 'method';
        b.setAttribute(attr, r.key);
        var dot = span('radio-dot');
        dot.setAttribute('aria-hidden', 'true');
        var copy = span('method-copy');
        copy.appendChild(span('method-label'));
        copy.appendChild(span('method-sub'));
        b.appendChild(dot);
        b.appendChild(copy);
        b.addEventListener('click', function () { onClick(b); });
      }
      b.setAttribute('data-label', r.name);
      b.querySelector('.method-label').textContent = r.label;
      b.querySelector('.method-sub').textContent = r.sub;
      listEl.appendChild(b);
    });
    Object.keys(old).forEach(function (k) { listEl.removeChild(old[k]); });
  }

  function updateProgress() {
    var steps = STEPS[flow];
    if (!progressEl || steps.length <= 1) { hide(progressEl); return; }
    show(progressEl);
    progSegs.textContent = '';
    for (var i = 0; i < steps.length; i++) {
      var seg = document.createElement('span');
      seg.className = 'seg' + (i <= stepIdx ? ' on' : '');
      progSegs.appendChild(seg);
    }
    // visibility (not display) so the left arrow keeps its slot on step 1 —
    // the transparent right mirror then balances it and the segments stay centred.
    progBack.style.visibility = stepIdx > 0 ? '' : 'hidden';
  }
  function renderStep() {
    if (visible(successEl)) return; // it stays until 'Done'
    ALL.forEach(function (x) { hide(id(x)); });
    show(id(STEPS[flow][stepIdx]));
    updateProgress();
    window.scrollTo(0, 0);
  }
  function goStep(name) {
    var i = STEPS[flow].indexOf(name);
    if (i >= 0) { stepIdx = i; renderStep(); }
  }
  function setFlow(f) {
    if (!STEPS[f]) return;
    flow = f;
    stepIdx = 0;
    if (tabTip && tabReq) {
      var t = f === 'tip';
      tabTip.classList.toggle('active', t); tabTip.setAttribute('aria-selected', String(t));
      tabReq.classList.toggle('active', !t); tabReq.setAttribute('aria-selected', String(!t));
    }
    renderStep();
  }
  if (progBack) progBack.addEventListener('click', function () { if (stepIdx > 0) { stepIdx -= 1; renderStep(); } });
  if (tabTip) tabTip.addEventListener('click', function () { setFlow('tip'); });
  if (tabReq) tabReq.addEventListener('click', function () { setFlow('request'); });

  // -------------------------------------------------------------- tip step
  // What the field says, in minor units: null when it is empty, NaN when it
  // cannot be read. '19,000' is refused, not taken for 19. The app has the same
  // rule (suggested_amounts.dart, SuggestedAmounts.parse).
  function readAmount() {
    var text = amountEl.value.replace(/\\s/g, '');
    if (!text) return null;
    var readable = current.factor === 1 ? /^\\d+$/ : /^\\d+([.,]\\d{1,2})?$/;
    return readable.test(text) ? Math.round(parseFloat(text.replace(',', '.')) * current.factor) : NaN;
  }
  // The amount of the tip. Null when there is none that can be sent, and
  // amountProblem() says why.
  function parseAmount() {
    var a = current ? readAmount() : null;
    return a !== null && a >= current.min && a <= current.max ? a : null;
  }
  function amountProblem() {
    if (isNaN(readAmount())) {
      return 'Please type a plain number, without a comma or a dot' + (current.factor === 1 ? '' : ' for thousands') + ', like 2000.';
    }
    return 'Please enter an amount from ' + money(current.min, current) + ' to ' + money(current.max, current) + '.';
  }
  function refuseAmount() {
    changes.note = amountProblem();
    paintChanges();
    amountEl.focus();
  }
  // What Stripe is asked to fill in. Null when the link takes another currency
  // or Stripe would drop the amount: the button must not promise it then.
  function cardAmount() {
    var a = parseAmount();
    return a !== null && current.cardRange && a >= current.cardRange[0] && a <= current.cardRange[1] ? a : null;
  }
  function sizeAmount() {
    var len = amountEl.value.length || String(amountEl.placeholder).length || 1;
    amountEl.style.width = (len + 0.5) + 'ch';
    // A digit is about 0.68 of the font size wide. The sign needs room too.
    amountEl.style.fontSize = 'min(54px, calc((100vw - 110px) / ' + (len + 0.5) * 0.68 + '))';
  }
  function updateCta() {
    if (!current) return;
    paintChanges();
    if (outdated()) { ctaEl.textContent = 'Reload this page'; return; }
    var a = isCard ? cardAmount() : parseAmount();
    if (isCard) {
      ctaEl.textContent = a !== null ? 'Pay ' + money(a, current) + ' with card →' : 'Pay with card →';
      return;
    }
    ctaEl.textContent = a !== null
      ? 'Tip ' + money(a, current) + ' with ' + currentLabel + ' →'
      : 'Tip with ' + currentLabel + ' →';
  }
  // The fan typed the amount or tapped a button for it.
  function amountChanged() {
    changes.reset = false;
    changes.note = '';
    sizeAmount();
    updateCta();
  }
  function applySymbol(p) {
    if (p.symLeads) { symPre.textContent = p.sym; show(symPre); hide(symPost); }
    else { symPost.textContent = p.sym; show(symPost); hide(symPre); }
  }
  function buildChips(p) {
    chipsEl.textContent = '';
    p.chips.forEach(function (c) {
      var b = document.createElement('button');
      b.type = 'button';
      b.className = 'chip';
      b.textContent = money(c, p);
      b.addEventListener('click', function () { amountEl.value = plain(c, p); amountChanged(); });
      chipsEl.appendChild(b);
    });
    var other = document.createElement('button');
    other.type = 'button';
    other.className = 'chip other';
    other.textContent = 'Other';
    other.addEventListener('click', function () { amountEl.value = ''; amountChanged(); amountEl.focus(); });
    chipsEl.appendChild(other);
  }
  // Takes over the price rules of a method. Never the same number in another
  // currency: the field gets the middle preset then, as at the start.
  function usePricing(next) {
    var changed = !!current && current.code !== next.code;
    var fill = !current || (changed && amountEl.value.trim());
    current = next;
    if (fill) amountEl.value = plain(current.chips[1], current);
    if (!changed) return;
    changes.currency = true;
    changes.reset = !!fill;
    changes.note = ''; // it named amounts of the currency before
    amountEl.blur(); // the next key still belongs to the number before
  }
  function selectMethod(btn) {
    changes.note = '';
    switchMethod(btn);
    paintMethod();
  }
  function switchMethod(btn) {
    currentKey = btn.getAttribute('data-method');
    usePricing(methods[currentKey]);
    isCard = currentKey === 'card';
    currentLabel = btn.getAttribute('data-label') || '';
    each(methodListEl.querySelectorAll('.method'), function (m) { m.classList.remove('selected'); });
    btn.classList.add('selected');
  }
  function paintMethod() {
    applySymbol(current);
    buildChips(current);
    amountEl.placeholder = plain(current.chips[1], current);
    sizeAmount();
    updateCta();
  }
  function openStripe(href) {
    if (!href) return;
    if (isDesktop()) {
      // Not 'noopener': with it the answer is null also when the tab opened,
      // and a tab that the browser blocked would leave the fan with nothing.
      var tab = window.open(href, '_blank');
      if (tab) { tab.opener = null; return; }
    }
    location.href = href;
  }

  // ------------------------------------------------- what the artist changes
  var methodsApplied = JSON.stringify(methods);
  // Every method but the card needs the form, which a page that was opened with
  // card alone does not have.
  function payableHere(key) { return hasDetails || key === 'card' || key === 'stripe'; }
  function applyMethods(offered) {
    var next = {};
    Object.keys(offered).forEach(function (k) { if (payableHere(k)) next[k] = offered[k]; });
    var text = JSON.stringify(next);
    if (text === methodsApplied) return;
    var code = current.code;
    var promised = isCard ? cardAmount() : null; // the button says 'Pay 8 €'
    var wasOutdated = outdated();
    methods = next;
    var keys = Object.keys(methods);
    syncMethodRows(methodListEl, 'data-method', keys.map(function (k) {
      return { key: k, name: methods[k].name, label: methods[k].label, sub: methods[k].sub };
    }), selectMethod);
    if (fallbackEl) fallbackEl.textContent = '';
    keys.forEach(function (k) {
      if (k === 'card') return;
      var a = document.createElement('a');
      a.href = methods[k].href;
      a.rel = 'noopener';
      a.textContent = 'Open ' + methods[k].name;
      fallbackEl.appendChild(a);
    });

    var gone = methods[currentKey] ? '' : currentLabel;
    if (gone) changes.gone[currentKey] = gone;
    var first = methodListEl.querySelector('.method');
    if (first && (gone || wasOutdated)) switchMethod(first);
    else if (!gone) usePricing(methods[currentKey]);
    var stop = gone || code !== current.code;
    var dropped = !stop && promised !== null && cardAmount() === null;
    if (dropped) changes.card = true;
    // The details step of a song belongs to applyRequests.
    if (stop && visible(detailsEl) && mode === 'tip') goStep('s-tip');
    paintMethod();
    if (stop || dropped) noticed(tipErrEl);
    methodsApplied = text;
  }
  function closeRequests() {
    if (tabReq) hide(tabReq);
    if (flow !== 'request') return;
    setFlow('tip');
    changes.closed = true;
    paintChanges();
    noticed(tipErrEl);
  }
  // Questions are numbered: an answer that was overtaken by a newer one is old.
  var asked = 0, applied = 0;
  var BROKEN = 'This page could not load the latest prices. Please reload it.';
  // False when the page failed to take the answer over: it may then show old
  // prices, which is not the same as having had no answer.
  function apply(data, number) {
    if (number < applied) return true;
    applied = number;
    try {
      if (data.offer) applyMethods(data.offer.methods);
      if (data.open) applyRequests(data);
      else if (req) closeRequests();
      return true;
    } catch (e) {
      console.error(e);
      return false;
    }
  }
  // Asks what is on offer now. [then] hears once: 'ok', 'gone' when the page
  // no longer exists, 'broken' when the page could not take the answer over,
  // or 'none' when no answer came. Four seconds, because a
  // browser lets a tap open a new tab for about five.
  function refresh(then) {
    var number = ++asked;
    var timer = setTimeout(function () { end('none'); }, 4000);
    function end(state) {
      if (!then) return;
      var tellIt = then;
      then = null;
      clearTimeout(timer);
      tellIt(state);
    }
    fetch(location.pathname.replace(/\\/+$/, '') + '/queue').then(function (res) {
      if (res.status === 404) return null;
      if (!res.ok) throw new Error('http ' + res.status);
      return res.json();
    }).then(function (data) {
      end(!data ? 'gone' : apply(data, number) ? 'ok' : 'broken');
    }, function () { end('none'); });
  }
  // A card payment leaves for Stripe without passing our server, so the page
  // asks right before. [picked] is what the fan chose and [price] what it
  // costs: when either is another one after the answer, the fan has not agreed
  // to it, and apply() has said what is new. Without an answer the link of the
  // page is still right: a Stripe link never changes its price or currency.
  function payByCard(btn, errorEl, paint, picked, price, href) {
    var before = [picked(), price()].join();
    btn.disabled = true;
    btn.textContent = 'One moment…';
    refresh(function (state) {
      btn.disabled = false;
      paint();
      if ([picked(), price()].join() !== before) return;
      if (state === 'gone') tell(errorEl, 'This tip page is no longer active. Ask the performer for the current QR code.');
      else if (state === 'broken') tell(errorEl, BROKEN);
      else openStripe(href());
    });
  }
  function renewVerification() {
    spent = false;
    if (window.turnstile && window.turnstile.reset) window.turnstile.reset();
  }
  // One form at a time: the verification is good for one, and the next one is
  // there only after the answer.
  function paintSubmit() {
    submitEl.disabled = !!sending;
    submitEl.textContent = sending && sending.form !== opened
      ? 'Your ' + (sending.isReq ? 'song request' : 'tip') + ' is still being sent…'
      : 'Open ' + appLabel + ' →';
  }
  // Where the step that the fan is on shows its messages.
  function errorHere() {
    return { 's-tip': tipErrEl, 's-songs': id('songs-error'), 's-votes': id('req-error'), 's-details': errEl }[STEPS[flow][stepIdx]];
  }
  // Says it on that step, next to what stands there already.
  function tellMore(text) {
    var el = errorHere();
    var before = el === tipErrEl ? changes.note : visible(el) && el.textContent;
    tell(el, (before ? before + ' ' : '') + text);
  }
  function openDetails(title, label) {
    // The fan sent something, stayed on the page and goes on.
    if (spent) renewVerification();
    appLabel = label;
    hide(errEl);
    hide(fallbackEl);
    titleEl.textContent = title;
    opened += 1;
    paintSubmit();
    goStep('s-details');
  }

  if (methodListEl) {
    each(methodListEl.querySelectorAll('.method'), function (btn) {
      btn.addEventListener('click', function () { selectMethod(btn); });
    });
    var firstMethod = methodListEl.querySelector('.method');
    if (firstMethod) selectMethod(firstMethod);
    amountEl.addEventListener('input', amountChanged);
    ctaEl.addEventListener('click', function () {
      if (unread()) return;
      if (outdated()) { location.reload(); return; }
      changes = { gone: {} };
      paintChanges();
      // An empty field may go to Stripe, which asks for the amount.
      if (isCard ? isNaN(readAmount()) : parseAmount() === null) { refuseAmount(); return; }
      if (isCard) {
        var promised = cardAmount();
        payByCard(ctaEl, tipErrEl, updateCta, function () {
          return [flow, stepIdx, currentKey, amountEl.value];
        }, function () { return [current.code, outdated(), promised !== null && cardAmount() === null]; }, function () {
          // Stripe fills the amount in; the fan can still change it there.
          var a = cardAmount();
          return current.href + (a !== null ? '?prefilled_amount=' + a : '');
        });
        return;
      }
      mode = 'tip';
      methodInput.value = currentKey;
      openDetails('Tip ' + money(parseAmount(), current) + ' with ' + currentLabel, currentLabel);
    });
  }

  // ------------------------------------------------------------ details step
  if (form) {
    document.addEventListener('visibilitychange', function () {
      if (sent && document.visibilityState === 'visible') showSuccess();
    });
    form.addEventListener('submit', function (ev) {
      ev.preventDefault();
      if (unread() || sending) return;
      hide(errEl);
      var name = id('f-name').value.trim();
      if (name.indexOf(':') !== -1) {
        errEl.textContent = 'Please leave the ":" character out of your name.';
        show(errEl);
        return;
      }
      var body = { method: methodInput.value, name: name, message: id('f-message').value };
      if (mode === 'request') {
        body.songId = reqSong.id;
        body.votes = votes;
        // What the title above the form says. The server refuses another price.
        body.shownAmountMinor = songTotal();
        body.shownCurrency = req.currency.toLowerCase();
      } else {
        var a = parseAmount();
        if (a === null) { errEl.textContent = amountProblem(); show(errEl); return; }
        body.amountMinor = a;
        body.shownCurrency = current.code.toLowerCase();
      }
      var tokenEl = form.querySelector('[name="cf-turnstile-response"]');
      var token = tokenEl ? tokenEl.value : '';
      if (!token) { errEl.textContent = 'Please complete the verification above.'; show(errEl); return; }
      body.turnstileToken = token;
      // The fan can open another form before the answer comes.
      var isReq = mode === 'request';
      var app = appLabel;
      var mine = opened;
      sending = { form: mine, isReq: isReq };
      paintSubmit();
      var number = ++asked;
      // After 30 seconds the form counts as failed, and its answer comes too late:
      // the fan may be in another form by then.
      var over = false;
      var timer = setTimeout(function () { failed(); }, 30000);
      function end() { over = true; clearTimeout(timer); }
      fetch(location.pathname.replace(/\\/+$/, '') + '/tips', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify(body)
      }).then(function (res) {
        if (res.ok) return res.json();
        return res.json().catch(function () { return {}; }).then(function (refusal) {
          var e = new Error('http ' + res.status);
          e.status = res.status;
          e.refusal = refusal;
          throw e;
        });
      }).then(function (data) {
        if (over) return;
        var redirectUrl = data.redirectUrl;
        end();
        sent = { isReq: isReq, app: app, songId: body.songId };
        sending = null;
        spent = true; // renewed later: this page is about to be left
        if (opened !== mine) { renewVerification(); paintSubmit(); } // the next form waits for it
        location.href = redirectUrl;
      }).catch(failed);
      function failed(e) {
        if (over) return;
        end();
        sending = null;
        paintSubmit();
        // The thank-you for an earlier form covers the steps, or will when the fan
        // is back.
        var covered = visible(successEl) || (!!sent && document.visibilityState !== 'visible');
        var stayed = opened === mine && visible(detailsEl) && !covered;
        var refusal = (e && e.refusal) || {};
        // Only a refusal says that nothing was stored. 'verification failed' does
        // not: a browser that lost the answer sends the form again by itself, and
        // the first one has used the verification.
        var refused = !!e && e.status >= 400 && e.status < 500 && refusal.error !== 'verification failed';
        told = false;
        if (refusal.error === 'requests_closed') closeRequests();
        // A refusal brings the current offer along.
        else if (refusal.offer && !apply(refusal, number)) tell(stayed ? errEl : errorHere(), BROKEN);
        if (!stayed) {
          var text = 'Your ' + (isReq ? 'song request' : 'tip') + ' with ' + app +
            (refused ? ' was not sent.' : ' may not have been sent.');
          if (covered) afterThanks = text;
          else tellMore(text);
        }
        // Refused before the verification was looked at: it is still good.
        if (refusal.error === 'price_changed') return;
        if (stayed && !told) {
          errEl.textContent = 'Something went wrong sending your message. You can still pay directly:';
          show(errEl);
          if (!isReq) show(fallbackEl);
        }
        renewVerification();
      }
    });
  }

  function showSuccess() {
    var isReq = sent.isReq;
    var songId = sent.songId;
    id('success-app').textContent = sent.app || 'the app';
    sent = null;
    id('success-title').textContent = isReq ? 'Request sent!' : 'You tipped!';
    id('success-icon').textContent = isReq ? '♪' : '✓';
    var q = id('success-queue');
    thankedFor = songId;
    if (q) { if (isReq && req) { show(q); paintSuccessQueue(q); } else hide(q); }
    ALL.forEach(function (x) { hide(id(x)); });
    hide(progressEl);
    hide(tabsEl);
    show(successEl);
    if (spent) renewVerification(); // ready before the next form is
    successEl.classList.add('confetti-play');
    setTimeout(function () { successEl.classList.remove('confetti-play'); }, 2600);
    window.scrollTo(0, 0);
  }
  var doneBtn = successEl && successEl.querySelector('[data-done]');
  if (doneBtn) {
    doneBtn.addEventListener('click', function () {
      hide(successEl);
      if (req) show(tabsEl);
      stepIdx = 0;
      renderStep();
      if (afterThanks) tellMore(afterThanks);
      afterThanks = '';
    });
  }

  // ------------------------------------------------------------ song requests
  function songPrice(s) { return s.priceMinor !== undefined ? s.priceMinor : req.defaultPriceMinor; }
  function songTotal() { return songPrice(reqSong) * votes; }
  // The parts for song requests are in every page. They stay hidden and empty
  // until requests are open: at the start, or in a later answer to /queue.
  function setUpRequests() {
    var reqSection = id('requests');
    var byId = {};

    var songsErrEl = id('songs-error');
    var reqErrEl = id('req-error');
    var votesEl = id('r-votes');
    var totalEl = id('r-total');
    var songEl = id('r-song');
    var standingEl = id('r-standing');
    var rankEl = id('r-rank');
    var reqMethodListEl = id('req-method-list');
    var reqContinueEl = id('req-continue');
    var quantityEl = id('req-quantity');
    var reqErrEl = id('req-error');
    var searchEl = id('req-search');
    var groupUp = id('grp-up');
    var groupRest = id('grp-rest');
    var groupDone = id('grp-done');
    var groupUpTitle = id('grp-up-title');
    var groupRestTitle = id('grp-rest-title');
    var reqChoice = null;
    var NOT_PAYABLE = 'This song cannot be paid for right now. Please pick another one or ' +
      (hasDetails ? 'try again in a minute.' : 'reload this page.');

    // Takes over the song list of the server and gives every song its card.
    function setSongs(next) {
      req = next;
      var old = {};
      each(reqSection.querySelectorAll('button.song'), function (c) { old[c.getAttribute('data-song')] = c; });
      req.songs.forEach(function (s, i) {
        s.idx = i;
        var cardEl = old[s.id];
        delete old[s.id];
        if (!cardEl) {
          cardEl = document.createElement('button');
          cardEl.type = 'button';
          cardEl.className = 'song';
          cardEl.setAttribute('data-song', s.id);
          var rank = span('song-rank');
          rank.setAttribute('aria-hidden', 'true');
          var copy = span('song-copy');
          copy.appendChild(span('song-title'));
          [rank, copy, span('song-standing'), span('song-badge'), span('song-action')]
            .forEach(function (el) { cardEl.appendChild(el); });
          cardEl.addEventListener('click', function () { chooseSong(cardEl); });
          reqSection.appendChild(cardEl);
        }
        cardEl.querySelector('.song-title').textContent = s.title;
        var artist = cardEl.querySelector('.song-artist');
        if (s.artist && !artist) artist = cardEl.querySelector('.song-copy').appendChild(span('song-artist'));
        if (artist) artist.textContent = s.artist || '';
      });
      Object.keys(old).forEach(function (k) { old[k].parentNode.removeChild(old[k]); });
    }
    function isDone(e) { return !!(e && (e.s === 'p' || e.s === 'k')); }
    // Where THIS song would land if the fan added v votes: 1 + everyone whose
    // live total still beats the projected one (ties fall to the earlier song).
    function projectedRank(song, v) {
      var e0 = byId[song.id];
      var mine = (e0 ? e0.t : 0) + v * songPrice(song);
      var rank = 1;
      req.songs.forEach(function (s) {
        if (s.id === song.id) return;
        var e = byId[s.id];
        if (!e || e.c <= 0 || isDone(e)) return;
        if (e.t > mine || (e.t === mine && s.idx < song.idx)) rank += 1;
      });
      return rank;
    }
    function updateRank() {
      if (!reqSong || !rankEl) return;
      var proj = projectedRank(reqSong, votes);
      var top = proj === 1;
      rankEl.classList.toggle('top', top);
      rankEl.textContent = '';
      var lead = document.createElement('span');
      var num = document.createElement('span');
      num.className = 'rank-num';
      num.textContent = '#' + proj;
      if (top) {
        lead.textContent = 'Next to play —';
        rankEl.appendChild(lead);
        rankEl.appendChild(num);
      } else {
        lead.textContent = "You'd be";
        var tail = document.createElement('span');
        tail.textContent = 'in the queue';
        rankEl.appendChild(lead);
        rankEl.appendChild(num);
        rankEl.appendChild(tail);
      }
    }
    function rankedUp() {
      var up = req.songs.filter(function (s) {
        var e = byId[s.id];
        return e && e.c > 0 && !isDone(e);
      });
      up.sort(function (a, b) { return (byId[b.id].t - byId[a.id].t) || (a.idx - b.idx); });
      return up;
    }
    function songSort(a, b) {
      var ea = byId[a.id] || { t: 0, c: 0, s: 'q' };
      var eb = byId[b.id] || { t: 0, c: 0, s: 'q' };
      var da = isDone(ea), db = isDone(eb);
      if (da !== db) return da ? 1 : -1;
      var ha = ea.c > 0, hb = eb.c > 0;
      if (ha !== hb) return ha ? -1 : 1;
      if (ea.t !== eb.t) return eb.t - ea.t;
      return a.idx - b.idx;
    }
    function renderSongs() {
      var q = (searchEl && searchEl.value || '').trim().toLowerCase();
      var up = rankedUp();
      var anyUp = false, anyRest = false;
      req.songs.slice().sort(songSort).forEach(function (s) {
        var cardEl = reqSection.querySelector('button.song[data-song="' + s.id + '"]');
        if (!cardEl) return;
        var e = byId[s.id];
        var matches = !q || (s.title + ' ' + (s.artist || '')).toLowerCase().indexOf(q) !== -1;
        if (!matches) { hide(cardEl); return; }
        show(cardEl);
        var done = isDone(e);
        var hasVotes = !!(e && e.c > 0);
        var standing = cardEl.querySelector('.song-standing');
        var badge = cardEl.querySelector('.song-badge');
        var action = cardEl.querySelector('.song-action');
        var rankNode = cardEl.querySelector('.song-rank');
        // A played/skipped song can't be donated to — no clicks, no action.
        cardEl.classList.toggle('done', done);
        cardEl.disabled = done;
        if (hasVotes && !done) {
          standing.textContent = money(e.t, req) + ' · ' + e.c + (e.c === 1 ? ' fan' : ' fans');
          show(standing);
        } else { standing.textContent = ''; hide(standing); }
        if (done) { badge.textContent = e.s === 'p' ? 'Played' : 'Skipped'; show(badge); } else hide(badge);
        if (rankNode) {
          var rank = hasVotes && !done ? up.indexOf(s) + 1 : 0;
          rankNode.textContent = rank > 0 ? String(rank) : '';
        }
        if (action) {
          if (done) hide(action);
          else {
            show(action);
            action.textContent = hasVotes ? 'Boost' : 'Request · ' + money(songPrice(s), req);
            action.classList.toggle('boost', hasVotes);
          }
        }
        var target = done ? groupDone : (hasVotes ? groupUp : groupRest);
        if (target) target.appendChild(cardEl);
        if (target === groupUp) anyUp = true;
        if (target === groupRest) anyRest = true;
      });
      if (groupUpTitle) (anyUp ? show : hide)(groupUpTitle);
      if (groupRestTitle) (anyRest ? show : hide)(groupRestTitle);
      // The thank-you comes before the queue that has the fan's own request.
      if (visible(id('success-queue'))) paintSuccessQueue(id('success-queue'));
    }
    each(reqSection.querySelectorAll('button.song'), function (cardEl) {
      cardEl.addEventListener('click', function () { chooseSong(cardEl); });
    });
    var asking = false;
    // Only from here on is the queue worth a question every 15 seconds.
    function keepAsking() {
      if (asking) return;
      asking = true;
      setInterval(function () { if (document.visibilityState === 'visible') refresh(); }, 15000);
    }
    if (req) {
      Object.keys(req.queue || {}).forEach(function (k) {
        var e = req.queue[k];
        byId[k] = { t: e.t, c: e.c, s: e.s };
      });
      setSongs(req);
      renderSongs();
      keepAsking();
    }
    if (searchEl) searchEl.addEventListener('input', renderSongs);

    function refreshTotal() {
      votesEl.textContent = votes + (votes === 1 ? ' vote' : ' votes');
      totalEl.textContent = votes + ' × ' + money(songPrice(reqSong), req) + ' = ' + money(songTotal(), req);
      updateRank();
    }
    function updateReqContinue() {
      // Stripe opens with a quantity of 1, and a payment link cannot change that.
      // So the button names a sum only for one vote.
      var byHand = reqKey() === 'stripe' && votes > 1;
      quantityEl.textContent = byHand ? 'On the next page, set the quantity to ' + votes + '.' : '';
      (byHand ? show : hide)(quantityEl);
      if (!reqChoice) { reqContinueEl.textContent = 'Continue'; return; }
      reqContinueEl.textContent = byHand ? 'Pay with card →'
        : reqKey() === 'stripe' ? 'Pay ' + money(songTotal(), req) + ' with card →'
        : 'Continue with ' + (reqChoice.getAttribute('data-label') || '') + ' →';
    }
    function setVotes(n) {
      if (!reqSong || n < 1 || n > 50) return;
      votes = n;
      hide(reqErrEl);
      refreshTotal();
      updateReqContinue();
    }
    id('r-minus').addEventListener('click', function () { setVotes(votes - 1); });
    id('r-plus').addEventListener('click', function () { setVotes(votes + 1); });
    // The largest number of votes that still fits into one tip.
    function mostVotes() { return Math.floor(req.max / songPrice(reqSong)); }

    function reqKey() { return reqChoice ? reqChoice.getAttribute('data-reqmethod') : ''; }
    function chooseReqMethod(btn) {
      each(reqMethodListEl.querySelectorAll('.method'), function (m) { m.classList.remove('selected'); });
      if (btn) btn.classList.add('selected');
      reqChoice = btn;
    }
    // Offers the methods this song can be paid with and selects [key], or the
    // first one when the song has no [key].
    function offerReqMethods(key) {
      var stripeRadio = reqMethodListEl.querySelector('[data-reqmethod="stripe"]');
      if (stripeRadio) (reqSong.stripeUrl ? show : hide)(stripeRadio);
      chooseReqMethod((key && reqMethodListEl.querySelector('[data-reqmethod="' + key + '"]:not([hidden])')) ||
        reqMethodListEl.querySelector('.method:not([hidden])'));
    }
    function showStanding() {
      var e = byId[reqSong.id];
      songEl.textContent = (e && e.c > 0 ? 'Boost ' : 'Request ') + reqSong.title;
      standingEl.textContent = e && e.c > 0
        ? 'Currently #' + (rankedUp().indexOf(reqSong) + 1) + ' · ' + money(e.t, req) + ' from ' + e.c + (e.c === 1 ? ' fan' : ' fans')
        : 'Be the first to request this song';
    }
    function requestTitle() {
      return reqSong.title + ' · ' + votes + (votes === 1 ? ' vote' : ' votes') + ' · ' + money(songTotal(), req);
    }
    function findSong(sid) { return req.songs.filter(function (s) { return s.id === sid; })[0] || null; }
    function chooseSong(cardEl) {
      if (cardEl.disabled) return;
      var song = findSong(cardEl.getAttribute('data-song'));
      if (!song || isDone(byId[song.id])) return; // played/skipped — not donatable
      reqSong = song;
      votes = 1;
      hide(songsErrEl);
      hide(reqErrEl);
      showStanding();
      offerReqMethods('');
      refreshTotal();
      updateReqContinue();
      goStep('s-votes');
      if (!reqChoice) tell(reqErrEl, NOT_PAYABLE);
    }
    each(reqMethodListEl.querySelectorAll('.method'), function (btn) {
      btn.addEventListener('click', function () { pickReqMethod(btn); });
    });
    function pickReqMethod(btn) {
      chooseReqMethod(btn);
      hide(reqErrEl);
      updateReqContinue();
    }
    reqContinueEl.addEventListener('click', function () {
      if (!reqSong || !reqChoice || unread()) return;
      hide(reqErrEl);
      var m = reqKey();
      if (m === 'stripe') {
        payByCard(reqContinueEl, reqErrEl, updateReqContinue, function () {
          return [flow, stepIdx, reqSong && reqSong.id, votes, reqKey()];
        }, function () { return reqSong && [req.currency, songPrice(reqSong)]; }, function () { return reqSong.stripeUrl; });
        return;
      }
      var most = mostVotes();
      if (votes > most) {
        reqErrEl.textContent = 'You can send at most ' + money(req.max, req) + ' at once. Please choose ' +
          (most === 1 ? '1 vote.' : most + ' votes or fewer.');
        show(reqErrEl);
        return;
      }
      mode = 'request';
      methodInput.value = m;
      openDetails(requestTitle(), reqChoice.getAttribute('data-label') || '');
    });

    paintSuccessQueue = function (el) {
      el.textContent = '';
      rankedUp().slice(0, 3).forEach(function (s, i) {
        var e = byId[s.id];
        var row = document.createElement('div');
        row.className = 'sq-row' + (s.id === thankedFor ? ' mine' : '');
        var rank = document.createElement('span');
        rank.className = 'sq-rank';
        rank.textContent = String(i + 1);
        var name = document.createElement('span');
        name.className = 'sq-name';
        name.textContent = s.title + (s.artist ? ' — ' + s.artist : '');
        var amt = document.createElement('span');
        amt.className = 'sq-amt';
        amt.textContent = money(e.t, req) + ' · ' + e.c + (e.c === 1 ? ' fan' : ' fans');
        row.appendChild(rank); row.appendChild(name); row.appendChild(amt);
        el.appendChild(row);
      });
    };

    applyRequests = function (data) {
      show(tabReq);
      // The first time. After a sent tip the tabs come back with 'Done'.
      if (!visible(tabsEl) && !visible(successEl)) {
        show(tabsEl);
        movedAt = Date.now();
      }
      keepAsking();
      changes.closed = false;
      paintChanges();
      byId = {};
      data.songs.forEach(function (s) { byId[s.id] = { t: s.totalMinor, c: s.count, s: s.status }; });
      var next = data.offer && data.offer.requests;
      if (!next) { renderSongs(); return; }

      var was = reqSong && { key: reqKey(), price: songPrice(reqSong), currency: req.currency };
      if (was && reqChoice) was.label = reqChoice.getAttribute('data-label');
      setSongs(next);
      syncMethodRows(reqMethodListEl, 'data-reqmethod', req.rows.filter(function (row) { return payableHere(row.key); }), pickReqMethod);
      renderSongs();
      if (!reqSong) return;

      var atDetails = visible(detailsEl) && mode === 'request';
      var atSong = atDetails || visible(id('s-votes'));
      reqSong = findSong(reqSong.id);
      var over = reqSong && isDone(byId[reqSong.id]);
      if (!reqSong || (over && atSong)) {
        var why = !reqSong ? 'is no longer on the list.'
          : byId[reqSong.id].s === 'p' ? 'was already played.' : 'was skipped.';
        reqSong = null;
        chooseReqMethod(null);
        if (!atSong) return;
        goStep('s-songs');
        tell(songsErrEl, 'This song ' + why + ' Please pick another one.');
        return;
      }
      offerReqMethods(was.key);
      showStanding();
      refreshTotal();
      if (!reqContinueEl.disabled) updateReqContinue();
      if (!atSong) return;
      if (!was.key && reqChoice) hide(reqErrEl);

      var news = [];
      var otherMethod = was.key && was.key !== reqKey();
      if (otherMethod && reqChoice) news.push(was.label + ' is no longer available for this song.');
      if (was.currency !== req.currency) news.push('The currency is now ' + req.currency + '.');
      if (was.currency !== req.currency || was.price !== songPrice(reqSong)) {
        news.push('One vote is now ' + money(songPrice(reqSong), req) + '.');
      }
      if (atDetails) {
        titleEl.textContent = requestTitle();
        if (otherMethod || votes > mostVotes()) { goStep('s-votes'); atDetails = false; }
      }
      if (!reqChoice) {
        if (was.key || !visible(reqErrEl)) tell(reqErrEl, NOT_PAYABLE);
      } else if (news.length) {
        tell(atDetails ? errEl : reqErrEl, news.join(' ') + ' Check the total before you continue.');
      }
    };
  }
  setUpRequests();

  // A page that was in the background catches up when the fan returns. Until
  // song requests open, it asks only then and before a card payment: every
  // question is a database read.
  document.addEventListener('visibilitychange', function () {
    if (document.visibilityState === 'visible') refresh();
  });
  // Safari empties a field with autocomplete="off" when the fan comes back, just
  // after pageshow. It leaves a field alone whose value attribute has a text.
  window.addEventListener('pagehide', function () {
    each(main.querySelectorAll('input[autocomplete="off"]'), function (el) { el.defaultValue = el.value; });
  });
  // Back from Stripe: some browsers bring the old page back as it was.
  window.addEventListener('pageshow', function (ev) { if (ev.persisted) refresh(); });

  renderStep();
})();`;

const STYLE = `
:root { color-scheme: light dark; --accent: #e8542f; --accent-soft: #fdeee8; --bg: #faf6f1; --fg: #2b2018; --card: #ffffff; --muted: #8a7a6d; --line: #e7ddd3; --live: #7ab77a; --faint: #d8cabb; --field: #f1e9df; }
@media (prefers-color-scheme: dark) { :root { --bg: #1c1713; --fg: #f3ece4; --card: #292219; --muted: #a2917f; --line: #3d332a; --accent-soft: #3a231b; --faint: #4a3d31; --field: #241d16; } }
* { box-sizing: border-box; margin: 0; }
[hidden] { display: none !important; }
body { min-height: 100dvh; background: var(--bg); color: var(--fg); font: 16px/1.5 system-ui, -apple-system, "Segoe UI", sans-serif; display: flex; flex-direction: column; align-items: center; padding: 20px 16px 32px; }
@media (min-width: 768px) {
  body { justify-content: center; background: radial-gradient(90% 120% at 50% -20%, #f6ede3 0%, #efe4d6 55%, #e9dccb 100%); padding: 40px 20px; }
}
@media (min-width: 768px) and (prefers-color-scheme: dark) {
  body { background: radial-gradient(90% 120% at 50% -20%, #26201a 0%, #1f1a14 55%, #17130f 100%); }
}
main { width: 100%; max-width: 460px; }
.card { position: relative; background: var(--bg); border-radius: 24px; padding: 0; }
@media (min-width: 768px) { .card { border: 1px solid var(--line); box-shadow: 0 24px 70px rgba(43,32,24,.18); padding: 28px 28px 26px; } }
@media (min-width: 768px) and (prefers-color-scheme: dark) { .card { box-shadow: 0 24px 70px rgba(0,0,0,.5); } }
.hdr { display: flex; align-items: center; gap: 13px; }
.avatar { width: 48px; height: 48px; flex: 0 0 auto; border-radius: 50%; background: var(--accent-soft); color: var(--accent); display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 18px; }
.hdr-info { min-width: 0; }
h1 { font-size: 18px; font-weight: 800; margin: 0; overflow-wrap: anywhere; }
.hdr-msg { font-size: 12.5px; color: var(--muted); overflow-wrap: anywhere; white-space: pre-wrap; }
.live { display: flex; align-items: center; gap: 6px; font-size: 12px; color: var(--muted); margin-top: 1px; }
.live-dot { width: 7px; height: 7px; border-radius: 50%; background: var(--live); display: inline-block; }
.tabs { display: flex; gap: 4px; background: var(--line); border-radius: 13px; padding: 4px; margin: 18px 0 0; }
.tab { flex: 1; text-align: center; padding: 10px 0; border-radius: 10px; border: 0; background: transparent; color: var(--muted); font: inherit; font-weight: 600; font-size: 14px; cursor: pointer; display: flex; align-items: center; justify-content: center; gap: 7px; }
.tab.active { background: var(--card); color: var(--fg); font-weight: 700; box-shadow: 0 1px 3px rgba(0,0,0,.08); }
.tab-dot { width: 7px; height: 7px; border-radius: 50%; background: var(--accent); display: inline-block; }
/* Progress bar — a left chevron, the segments (flex:1), and a transparent
   mirror of the same chevron on the right. Two equal-width arrows keep the
   segments centred by pure symmetry — no absolute positioning, fully fluid. */
.progress { display: flex; align-items: center; gap: 12px; margin: 8px 0 2px; }
.prog-arrow { flex: 0 0 auto; display: inline-flex; align-items: center; justify-content: center; width: 16px; height: 22px; padding: 0; color: var(--muted); }
.prog-back { position: relative; border: 0; background: none; cursor: pointer; }
/* A ~40x40 square tap target, larger than the SVG, that doesn't grow the flex
   slot — so the segments' symmetry is untouched. */
.prog-back::before { content: ""; position: absolute; inset: -9px -12px; }
.prog-spacer { visibility: hidden; }
.prog-segs { display: flex; gap: 6px; flex: 1; min-width: 0; }
.seg { flex: 1; height: 4px; border-radius: 2px; background: var(--line); transition: background 0.2s; }
.seg.on { background: var(--accent); }
.step { margin-top: 18px; }
.step-title { font-size: 18px; font-weight: 800; overflow-wrap: anywhere; }
.step-sub { font-size: 13px; color: var(--muted); margin: 2px 0 14px; }
/* Amount */
.amt-row { display: flex; align-items: baseline; justify-content: center; gap: 3px; }
.amt-sym { font-size: 34px; font-weight: 800; color: var(--faint); }
.amt-input { width: 2ch; text-align: center; border: 0; background: transparent; color: var(--fg); font: inherit; font-size: 54px; font-weight: 800; letter-spacing: -0.02em; padding: 0; }
.amt-input::placeholder { color: var(--faint); }
.amt-input:focus { outline: none; }
.chips { display: flex; gap: 8px; justify-content: center; flex-wrap: wrap; margin: 12px 0 20px; }
.chip { padding: 9px 18px; border-radius: 999px; border: 1px solid var(--line); background: var(--card); color: var(--fg); cursor: pointer; font-weight: 700; font-size: 14px; }
.chip.other { border-style: dashed; border-color: var(--faint); background: transparent; color: var(--muted); font-weight: 600; }
/* Method radios */
.methods { display: flex; flex-direction: column; gap: 9px; }
.method { display: flex; align-items: center; gap: 12px; width: 100%; text-align: left; padding: 14px 16px; border-radius: 14px; border: 1px solid var(--line); background: var(--card); color: var(--fg); font: inherit; text-decoration: none; cursor: pointer; }
.method.selected { border: 2px solid var(--accent); padding: 13px 15px; }
.radio-dot { width: 20px; height: 20px; flex: 0 0 auto; border-radius: 50%; border: 2px solid var(--faint); box-sizing: border-box; }
.method.selected .radio-dot { border: 6px solid var(--accent); }
.method-copy { flex: 1; min-width: 0; }
.method-label { display: block; font-weight: 700; font-size: 15px; overflow-wrap: anywhere; }
.method-sub { display: block; font-size: 12px; color: var(--muted); margin-top: 1px; }
.cta { width: 100%; margin-top: 14px; padding: 16px; border: 0; border-radius: 16px; background: var(--accent); color: #fff; font-size: 17px; font-weight: 700; cursor: pointer; }
.cta:disabled { opacity: 0.6; }
.tip-error, .field-error { color: #c0392b; margin-top: 10px; font-size: 13px; }
.fallback a { display: block; margin-top: 8px; color: var(--accent); }
/* Details step */
label { display: block; font-size: 12px; color: var(--muted); margin: 12px 0 5px; }
input, textarea { width: 100%; padding: 12px 14px; border: 1px solid var(--line); border-radius: 12px; background: var(--field); color: var(--fg); font: inherit; font-size: 16px; }
.amt-input { background: transparent; }
textarea { resize: vertical; min-height: 60px; }
.turnstile-slot { margin-top: 14px; min-height: 66px; }
#f-submit { width: 100%; margin-top: 16px; padding: 15px; border: 0; border-radius: 14px; background: var(--accent); color: #fff; font-size: 16px; font-weight: 700; cursor: pointer; }
#f-submit:disabled { opacity: 0.6; }
/* Song list */
.search-wrap { display: flex; align-items: center; gap: 9px; padding: 11px 14px; border: 1px solid var(--line); border-radius: 12px; background: var(--card); color: var(--muted); margin-bottom: 6px; }
.search-wrap .glass { font-size: 15px; flex: 0 0 auto; }
#req-search { border: 0; background: none; padding: 0; flex: 1; color: var(--fg); font: inherit; font-size: 16px; }
#req-search::placeholder { color: var(--muted); }
.req-hint { color: var(--muted); font-size: 12.5px; margin: 6px 2px 4px; }
.song-group-title { font-size: 11.5px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; color: var(--muted); margin: 14px 2px 8px; }
button.song { display: flex; align-items: center; gap: 11px; width: 100%; text-align: left; padding: 12px 14px; margin: 8px 0; border-radius: 13px; border: 1px solid var(--line); background: var(--card); color: var(--fg); font: inherit; cursor: pointer; }
button.song.done { opacity: 0.5; cursor: default; }
.song-rank { width: 18px; flex: 0 0 auto; font-weight: 800; color: var(--accent); font-size: 15px; text-align: center; }
.song-copy { flex: 1; min-width: 0; }
.song-title { display: block; font-weight: 700; font-size: 14.5px; overflow-wrap: anywhere; }
.song-artist { display: block; color: var(--muted); font-size: 12px; overflow-wrap: anywhere; }
.song-standing { color: var(--accent); font-size: 13px; font-weight: 800; white-space: nowrap; text-align: right; }
.song-badge { font-size: 10px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.05em; color: var(--muted); border: 1px solid var(--line); border-radius: 8px; padding: 2px 7px; white-space: nowrap; }
.song-action { flex: 0 0 auto; padding: 9px 15px; border-radius: 11px; border: 0; background: var(--accent); color: #fff; font-size: 13px; font-weight: 700; white-space: nowrap; }
.song-action.boost { background: var(--accent-soft); color: var(--accent); border: 1px solid var(--accent); }
/* Votes step */
.req-standing { display: block; font-size: 13px; color: var(--muted); margin: 2px 0 14px; }
.stepper { display: flex; align-items: center; gap: 14px; margin: 6px 0 6px; }
.stepper button { width: 46px; height: 46px; border-radius: 13px; border: 1px solid var(--line); background: var(--card); color: var(--fg); font-size: 22px; cursor: pointer; box-shadow: 0 1px 2px rgba(0,0,0,.05); }
.stepper button:active { background: var(--bg); }
#r-votes { flex: 1; text-align: center; font-size: 20px; font-weight: 800; }
.req-quantity { margin-top: 14px; text-align: center; font-size: 15px; font-weight: 700; }
#r-total { text-align: center; color: var(--muted); font-size: 13px; margin-bottom: 10px; }
.rank-pill { display: flex; align-items: center; justify-content: center; gap: 7px; text-align: center; margin-bottom: 16px; padding: 11px 12px; border-radius: 12px; border: 1px solid var(--accent); background: var(--accent-soft); color: var(--accent); font-size: 14px; font-weight: 800; transition: background 0.15s, color 0.15s; }
.rank-pill.top { background: var(--accent); color: #fff; }
.rank-pill .rank-num { font-size: 16px; }
/* Success */
#success { text-align: center; padding-top: 8px; }
.success-icon { width: 76px; height: 76px; border-radius: 50%; background: var(--accent); color: #fff; display: flex; align-items: center; justify-content: center; font-size: 34px; margin: 8px auto 0; box-shadow: 0 10px 30px rgba(232,84,47,.35); }
.success-title { font-size: 24px; font-weight: 800; margin: 16px 0 4px; }
.success-msg { font-size: 14px; color: var(--muted); overflow-wrap: anywhere; }
#success-queue { margin-top: 18px; display: flex; flex-direction: column; gap: 7px; text-align: left; }
.sq-row { display: flex; align-items: center; gap: 11px; padding: 12px 14px; border-radius: 13px; background: var(--card); border: 1px solid var(--line); }
.sq-row.mine { border: 2px solid var(--accent); box-shadow: 0 4px 14px rgba(232,84,47,.15); }
.sq-rank { width: 18px; flex: 0 0 auto; font-weight: 800; font-size: 15px; color: var(--muted); }
.sq-row.mine .sq-rank { color: var(--accent); }
.sq-name { flex: 1; min-width: 0; font-weight: 700; font-size: 14px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.sq-amt { flex: 0 0 auto; font-size: 12.5px; font-weight: 800; color: var(--muted); }
.sq-row.mine .sq-amt { color: var(--accent); }
.success-again { width: 100%; margin-top: 18px; padding: 14px; border: 1px solid var(--line); border-radius: 14px; background: var(--card); color: var(--fg); font: inherit; font-weight: 600; cursor: pointer; }
/* Confetti */
.confetti-piece { position: absolute; pointer-events: none; opacity: 0; border-radius: 2px; }
.confetti-play .confetti-piece { animation: confetti-fall 1.8s ease-out forwards; }
@keyframes confetti-fall { 0% { opacity: 1; transform: translateY(0) rotate(0deg); } 100% { opacity: 0; transform: translateY(150px) rotate(150deg); } }
/* Footer */
footer { margin: 22px 4px 0; font-size: 11.5px; line-height: 1.5; color: var(--muted); text-align: center; }
footer a { color: inherit; }
footer p + p { margin-top: 8px; }
.notice { margin-top: 14px; font-size: 12.5px; line-height: 1.45; color: var(--muted); }
.notice a { color: inherit; }
`;

const CURRENCY_SYMBOLS: Record<string, { sym: string; leads: boolean }> = {
  eur: { sym: "€", leads: false },
  gbp: { sym: "£", leads: true },
  usd: { sym: "$", leads: true },
  aud: { sym: "$", leads: true },
  cad: { sym: "$", leads: true },
  nzd: { sym: "$", leads: true },
  jpy: { sym: "¥", leads: true },
  cny: { sym: "¥", leads: true },
  chf: { sym: "CHF", leads: false },
  sek: { sym: "kr", leads: false },
  nok: { sym: "kr", leads: false },
  dkk: { sym: "kr", leads: false },
  isk: { sym: "kr", leads: false },
  pln: { sym: "zł", leads: false },
  czk: { sym: "Kč", leads: false },
  huf: { sym: "Ft", leads: false },
  ron: { sym: "lei", leads: false },
  bgn: { sym: "лв", leads: false },
  inr: { sym: "₹", leads: true },
  brl: { sym: "R$", leads: true },
  mxn: { sym: "$", leads: true },
  zar: { sym: "R", leads: true },
  try: { sym: "₺", leads: true },
  ils: { sym: "₪", leads: true },
  krw: { sym: "₩", leads: true },
};

function symbolFor(currency: string): { sym: string; leads: boolean } {
  return CURRENCY_SYMBOLS[currency] ?? { sym: currency.toUpperCase(), leads: false };
}

/** How one method prices a tip: currency, symbol/placement, factor, bounds,
 * and the three buttons in minor units. [own] are the artist's amounts; a
 * method that collects in another currency keeps the usual ones. */
function pricing(currency: string, own?: SuggestedAmounts | null) {
  const zeroDecimal = ZERO_DECIMAL.has(currency);
  const { sym, leads } = symbolFor(currency);
  return {
    code: currency.toUpperCase(),
    sym,
    symLeads: leads,
    factor: zeroDecimal ? 1 : 100,
    chips: own?.currency === currency ? own.amounts : usualAmounts(currency),
    ...amountBounds(currency),
  };
}

type Pricing = ReturnType<typeof pricing>;

/**
 * The smallest and the largest amount, in minor units, that the card button
 * names and Stripe fills in. A currency that is not here gets no amount.
 *
 * Smallest: Stripe ignores an amount below its minimum charge
 * (https://docs.stripe.com/currencies#minimum-and-maximum-charge-amounts), and
 * a charge that is converted for the payout has to reach the minimum of the
 * PAYOUT currency. This page does not know that one, so each value is at least
 * the documented minimum and worth about 0.65 € or more, which is above the
 * minimum of every payout currency in Stripe's list.
 *
 * Largest: above a maximum per currency, a round number near 10,000 USD, Stripe
 * leaves its field empty. It is not documented and may follow the exchange
 * rate, so each value is one round step below what Stripe took when measured:
 * 80,000 kr where it took 90,000. Forint and rupees stop below 1,000,000.
 */
const CARD_RANGE: Record<string, [number, number]> = {
  eur: [100, 900_000], usd: [100, 900_000], gbp: [100, 900_000], chf: [100, 900_000], sgd: [100, 900_000],
  cad: [150, 900_000], aud: [150, 900_000], nzd: [150, 900_000],
  pln: [300, 3_000_000], ron: [400, 3_000_000], brl: [500, 3_000_000],
  ils: [300, 2_000_000], aed: [300, 2_000_000],
  dkk: [500, 5_000_000], hkd: [700, 6_000_000], sek: [800, 8_000_000], nok: [900, 8_000_000],
  mxn: [1500, 10_000_000], czk: [1800, 10_000_000],
  inr: [7000, 90_000_000], huf: [25_000, 90_000_000],
  jpy: [120, 900_000],
};

/** Null: the card button works without an amount. Only a link known to take
 * the page's currency gets one, or 5 € would become 5 kr at Stripe. */
function cardRange(profile: JarProfile, link: StripeLinkCurrency | undefined): [number, number] | null {
  const known = link !== undefined && link.url === profile.methods.stripeUrl && link.currency === profile.currency;
  return known ? CARD_RANGE[profile.currency] ?? null : null;
}

/**
 * Minor units → human string ("3", "5.50", or "500" on a zero-decimal
 * currency). The inline script carries the same logic so a queue poll repaints
 * a standing into exactly the server-rendered string.
 */
function formatMinor(minor: number, factor: number): string {
  const v = minor / factor;
  return factor === 1 || Number.isInteger(v) ? String(v) : v.toFixed(2);
}

/** Minor units → a currency-marked string ("5 €", "£5", "19 000 Ft"). */
function moneyMinor(minor: number, p: Pricing): string {
  let num = formatMinor(minor, p.factor);
  if (minor / p.factor >= 10_000) num = num.replace(/\B(?=(\d{3})+(?!\d))/g, "\u00a0");
  return p.symLeads ? `${p.sym}${num}` : `${num}\u00a0${p.sym}`;
}

/** Up to two initials for the header avatar — cosmetic, escaped like anything. */
function initials(name: string): string {
  const stripped = name.replace(/^(the|a|an)\s+/i, "").trim() || name.trim();
  const words = stripped.split(/\s+/).filter(Boolean);
  if (words.length >= 2) {
    return (([...words[0]!][0] ?? "") + ([...words[1]!][0] ?? "")).toUpperCase();
  }
  return [...(words[0] ?? name)].slice(0, 2).join("").toUpperCase();
}

/** A handful of hardcoded confetti pieces, matching the design's burst. */
const CONFETTI = [
  { l: "18%", t: "6%", w: 9, h: 15, c: "var(--accent)", r: 24 },
  { l: "30%", t: "2%", w: 8, h: 8, c: "#f2b04c", r: 0 },
  { l: "46%", t: "8%", w: 9, h: 15, c: "var(--live)", r: -32 },
  { l: "60%", t: "2%", w: 9, h: 9, c: "#5a9bd4", r: 0 },
  { l: "74%", t: "7%", w: 9, h: 15, c: "#d46a9e", r: 50 },
  { l: "10%", t: "14%", w: 8, h: 8, c: "#5a9bd4", r: 0 },
  { l: "56%", t: "14%", w: 9, h: 14, c: "var(--accent)", r: 66 },
  { l: "86%", t: "12%", w: 8, h: 8, c: "#f2b04c", r: 0 },
];

function confetti(): SafeHtml {
  return html`${CONFETTI.map((p) =>
    raw(
      `<span class="confetti-piece" style="left:${p.l};top:${p.t};width:${p.w}px;height:${p.h}px;background:${p.c};transform:rotate(${p.r}deg)"></span>`,
    ),
  )}`;
}

/** Left chevron for the progress Back arrow — and its transparent mirror. */
const CHEVRON = raw(
  '<svg viewBox="0 0 8 14" width="8" height="14" fill="none" aria-hidden="true"><path d="M6.5 1 1.5 7l5 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
);

const LABELS: Record<string, string> = { revolut: "Revolut", mobilepay: "MobilePay", monzo: "Monzo" };
const SUBTEXT: Record<string, string> = {
  revolut: "Opens the Revolut app to finish",
  mobilepay: "Opens the MobilePay app to finish",
  monzo: "Opens the Monzo app to finish",
};

/** What a payment method's row says. The page's script builds the same row. */
interface MethodRow {
  key: string;
  name: string;
  label: string;
  sub: string;
}

/** One method radio row (shared by the tip step and the votes step). */
function methodRow(attr: "data-method" | "data-reqmethod", row: MethodRow, hidden = false): SafeHtml {
  return html`<button type="button" class="method"${raw(` ${attr}="${escapeHtml(row.key)}"`)} data-label="${row.name}"${hidden ? raw(" hidden") : ""}>
    <span class="radio-dot" aria-hidden="true"></span>
    <span class="method-copy"><span class="method-label">${row.label}</span><span class="method-sub">${row.sub}</span></span>
  </button>`;
}

const CARD_LABEL = "Card · Apple Pay · Google Pay";
const CARD_SUB = "Opens the secure Stripe payment page";

/** One way to send a tip: its price rules, its row and its link. */
type MethodOffer = Pricing & Omit<MethodRow, "key"> & { href: string; cardRange?: [number, number] | null };

/** The songs on sale and how they can be paid. */
interface RequestsOffer {
  currency: string;
  sym: string;
  symLeads: boolean;
  factor: number;
  /** The largest tip, which votes must not exceed. */
  max: number;
  defaultPriceMinor: number;
  rows: MethodRow[];
  songs: RequestSong[];
}

/** Everything on a tip page that has a price or a link. The page is rendered
 * from it, and GET /queue sends it again to pages that are already open. */
export interface TipOffer {
  methods: Record<string, MethodOffer>;
  /** Only while song requests are open. */
  requests?: RequestsOffer;
}

export function requestsAreOpen(
  config: RequestsConfig | undefined,
  live: RequestsLive | undefined,
  now: number,
): boolean {
  return config?.enabled === true && (live?.openUntilMs ?? 0) > now;
}

export function tipOffer(
  profile: JarProfile,
  config: RequestsConfig | undefined,
  live: RequestsLive | undefined,
  context: Pick<TipPageContext, "suggestedAmounts" | "stripeLink">,
  now: number,
): TipOffer {
  const currency = profile.currency; // validated ^[a-z]{3}$
  // Amounts from before the artist changed the currency are not shown, not
  // even by a method that still collects in the old one.
  const own = context.suggestedAmounts?.currency === currency ? context.suggestedAmounts : null;
  const initial = pricing(currency, own);

  const methods: Record<string, MethodOffer> = {};
  if (profile.methods.stripeUrl) {
    methods["card"] = {
      ...initial,
      cardRange: cardRange(profile, context.stripeLink),
      name: "Card",
      label: CARD_LABEL,
      sub: CARD_SUB,
      href: profile.methods.stripeUrl,
    };
  }
  for (const method of TIP_METHODS) {
    const href = bareMethodUrl(profile, method);
    if (href === null) continue;
    const price = pricing(methodCurrency(method, currency), own);
    const name = LABELS[method]!;
    const label = price.code === initial.code ? name : `${name} · ${price.code}`;
    methods[method] = { ...price, name, label, sub: SUBTEXT[method]!, href };
  }
  if (!config || !requestsAreOpen(config, live, now)) return { methods };

  const byCard = config.methods.includes("stripe");
  const rows: MethodRow[] = TIP_METHODS
    .filter((m) => methods[m]?.code === initial.code && config.methods.includes(m))
    .map((m) => ({ key: m, name: LABELS[m]!, label: LABELS[m]!, sub: SUBTEXT[m]! }));
  if (byCard && config.songs.some((s) => s.stripeUrl !== undefined)) {
    rows.push({
      key: "stripe",
      name: "Card",
      label: CARD_LABEL,
      sub: CARD_SUB,
    });
  }
  return {
    methods,
    requests: {
      currency: initial.code,
      sym: initial.sym,
      symLeads: initial.symLeads,
      factor: initial.factor,
      max: initial.max,
      defaultPriceMinor: config.defaultPriceMinor,
      rows,
      songs: config.songs.map((s) => ({
        id: s.id,
        title: s.title,
        ...(s.artist !== undefined ? { artist: s.artist } : {}),
        ...(s.priceMinor !== undefined ? { priceMinor: s.priceMinor } : {}),
        ...(byCard && s.stripeUrl !== undefined ? { stripeUrl: s.stripeUrl } : {}),
      })),
    },
  };
}

const PRIVACY_URL = "https://live.tips/privacy/";
const TERMS_URL = "https://live.tips/terms/";

/** Opens the fan's mail app with the page's address already in the text, so a
 * report names the page even when the fan does not. */
function reportUrl(pageUrl: string): string {
  const subject = encodeURIComponent("Report a tip page");
  const body = encodeURIComponent(`Page: ${pageUrl}\n\nWhat is wrong with it:\n`);
  return `mailto:contact@live.tips?subject=${subject}&body=${body}`;
}

/** Where this page's jar sends what a fan leaves, and the page's own address. */
export interface TipPageContext {
  /** isRouted(jar): tips are kept in an account's history, not in the queue. */
  routed: boolean;
  url: string;
  suggestedAmounts?: SuggestedAmounts | null;
  stripeLink?: StripeLinkCurrency;
}

/**
 * What happens to a tip, per route. It must stay true for the jar it is
 * rendered on: a fan decides from this whether to leave a name, and one who
 * pays by card reads it here or nowhere (that path skips the details form).
 */
function footer(context: TipPageContext, hasCard: boolean): SafeHtml {
  const fate = context.routed
    ? html`Your tip is kept in the performer's tip history. A name and message you leave are
    removed from it after 24 months.`
    : html`Your tip goes to the performer's screen, and the performer's own device may keep it. If
    the screen is away, the tip waits on our server for about an hour and is then deleted, unless
    the performer moves this page into an account. Then it is kept in their tip history, and a
    name and message are removed after 24 months.`;
  return html`<footer>
    <p>${fate} A name and message are optional and may be shown on screen in front of the
    audience.${hasCard ? " Card payments are handled by Stripe." : ""}</p>
    <p>Powered by <a href="https://live.tips" rel="noopener">live.tips</a> ·
    <a href="${PRIVACY_URL}" rel="noopener">Privacy</a> ·
    <a href="${TERMS_URL}" rel="noopener">Terms</a> ·
    <a href="${reportUrl(context.url)}">Report this page</a></p>
  </footer>`;
}

export function renderTipPage(
  profile: JarProfile,
  siteKey: string,
  requestsConfig: RequestsConfig | undefined,
  requestsLive: RequestsLive | undefined,
  context: TipPageContext,
): string {
  const offer = tipOffer(profile, requestsConfig, requestsLive, context, Date.now());
  const initial = pricing(profile.currency);
  const offered = Object.entries(offer.methods).map(([key, m]) => ({ key, ...m }));
  const methodRows = offered.map((m) => methodRow("data-method", m));
  const relayed = offered.filter((m) => m.key !== "card");
  const fallbackLinks = relayed.map((m) => html`<a href="${m.href}" rel="noopener">Open ${m.name}</a>`);

  // A card payment goes straight to Stripe, so it needs no form.
  const hasForm = relayed.length > 0;

  // ------------------------------------------------------ song requests (#64)
  // The tabs and steps are always in the page, so that requests can open while
  // a fan has it open. Until then they are hidden and hold no songs.
  let requestsAttr: SafeHtml | "" = "";
  let cards: SafeHtml[] = [];
  let reqMethodRows: SafeHtml[] = [];

  const requests = offer.requests;
  if (requests) {
    const liveSongs = requestsLive?.songs ?? {};
    const ordered = requests.songs
      .map((song, idx) => ({ song, idx, entry: liveSongs[song.id] }))
      .sort((a, b) => {
        const doneA = a.entry?.s === "p" || a.entry?.s === "k";
        const doneB = b.entry?.s === "p" || b.entry?.s === "k";
        if (doneA !== doneB) return doneA ? 1 : -1;
        const hasA = (a.entry?.c ?? 0) > 0;
        const hasB = (b.entry?.c ?? 0) > 0;
        if (hasA !== hasB) return hasA ? -1 : 1;
        if ((a.entry?.t ?? 0) !== (b.entry?.t ?? 0)) return (b.entry?.t ?? 0) - (a.entry?.t ?? 0);
        return a.idx - b.idx;
      });
    let rank = 0;

    cards = ordered.map(({ song, entry }) => {
      const done = entry !== undefined && (entry.s === "p" || entry.s === "k");
      const hasVotes = entry !== undefined && entry.c > 0;
      const badge = entry?.s === "p" ? "Played" : entry?.s === "k" ? "Skipped" : "";
      const standing = hasVotes && !done ? `${moneyMinor(entry!.t, initial)} · ${entry!.c} ${entry!.c === 1 ? "fan" : "fans"}` : "";
      const price = moneyMinor(song.priceMinor ?? requests.defaultPriceMinor, initial);
      const action = done ? "" : hasVotes ? "Boost" : `Request · ${price}`;
      const actionClass = `song-action${hasVotes && !done ? " boost" : ""}`;
      const rankLabel = hasVotes && !done ? String(++rank) : "";
      // A played/skipped song is disabled at render time — never donatable.
      return html`<button type="button" class="song${done ? " done" : ""}" data-song="${song.id}"${done ? raw(" disabled") : ""}>
    <span class="song-rank" aria-hidden="true">${rankLabel}</span>
    <span class="song-copy"><span class="song-title">${song.title}</span>${song.artist ? html`<span class="song-artist">${song.artist}</span>` : ""}</span>
    <span class="song-standing"${standing ? "" : raw(" hidden")}>${standing}</span>
    <span class="song-badge"${badge ? "" : raw(" hidden")}>${badge}</span>
    <span class="${actionClass}"${action ? "" : raw(" hidden")}>${action}</span>
  </button>`;
    });

    // The script shows the card for the songs that have a card link.
    reqMethodRows = requests.rows.map((row) => methodRow("data-reqmethod", row, row.key === "stripe"));

    requestsAttr = html` data-requests="${JSON.stringify({ ...requests, queue: liveSongs })}"`;
  }

  const songsStep = html`
  <section id="s-songs" class="step" hidden>
    <div class="search-wrap"><span class="glass" aria-hidden="true">⌕</span><input type="text" id="req-search" placeholder="Search songs or artists…" autocomplete="off"></div>
    <p class="tip-error" id="songs-error" role="alert" hidden></p>
    <p class="req-hint">Pick a song and chip in — every vote pushes it up the queue.</p>
    <div id="requests">
      <p class="song-group-title" id="grp-up-title" hidden>Up next</p>
      <div id="grp-up"></div>
      <p class="song-group-title" id="grp-rest-title" hidden>Not requested yet</p>
      <div id="grp-rest"></div>
      <div id="grp-done"></div>
      ${cards}
    </div>
  </section>`;

  const votesStep = html`
  <section id="s-votes" class="step" hidden>
    <div class="step-title" id="r-song"></div>
    <div class="req-standing" id="r-standing"></div>
    <div class="stepper">
      <button type="button" id="r-minus" aria-label="Fewer votes">−</button>
      <span id="r-votes">1 vote</span>
      <button type="button" id="r-plus" aria-label="More votes">＋</button>
    </div>
    <p id="r-total" aria-live="polite"></p>
    <div id="r-rank" class="rank-pill" aria-live="polite"></div>
    <div class="methods" id="req-method-list" role="radiogroup" aria-label="Payment method">
      ${reqMethodRows}
    </div>
    <p class="req-quantity" id="req-quantity" aria-live="polite" hidden></p>
    <button type="button" class="cta" id="req-continue">Continue</button>
    <p class="tip-error" id="req-error" role="alert" hidden></p>
  </section>`;

  const tabsBar = html`
  <div class="tabs" role="tablist"${requests ? "" : raw(" hidden")}>
    <button type="button" class="tab active" id="tab-tip" role="tab" aria-selected="true">Tip</button>
    <button type="button" class="tab" id="tab-requests" role="tab" aria-selected="false">Song requests<span class="tab-dot" aria-hidden="true"></span></button>
  </div>`;

  // ---------------------------------------------------------------- tip step
  const tipStep = offered.length > 0
    ? html`
  <section id="s-tip" class="step">
    <div class="amt-row">
      <span class="amt-sym" id="f-sym-pre" hidden></span>
      <input id="f-amount" class="amt-input" inputmode="decimal" autocomplete="off" placeholder="${formatMinor(offered[0]!.chips[1]!, offered[0]!.factor)}" aria-label="Amount">
      <span class="amt-sym" id="f-sym-post"></span>
    </div>
    <div class="chips" id="f-chips"></div>
    <div class="methods" id="method-list" role="radiogroup" aria-label="Payment method">
      ${methodRows}
    </div>
    <button type="button" class="cta" id="tip-cta">Continue</button>
    <p class="tip-error" id="tip-error" role="alert" hidden></p>
  </section>`
    : "";

  const detailsStep = hasForm
    ? html`
  <form id="s-details" class="step" hidden>
    <input type="hidden" id="f-method" value="">
    <div class="step-title" id="f-title">Send a tip</div>
    <p class="step-sub">Add a shout-out — it shows on the performer's screen.</p>
    <label for="f-name">Your name (optional)</label>
    <input id="f-name" maxlength="40" autocomplete="off" placeholder="Anonymous">
    <label for="f-message">Message (optional)</label>
    <textarea id="f-message" maxlength="200" placeholder="You guys rock!"></textarea>
    <div class="turnstile-slot"><div class="cf-turnstile" data-sitekey="${siteKey}"></div></div>
    <p class="notice">Name and message are optional and may be shown on screen in front of the audience. Please don't include anything sensitive. <a href="${PRIVACY_URL}" target="_blank" rel="noopener">Privacy</a> · <a href="${TERMS_URL}" target="_blank" rel="noopener">Terms</a></p>
    <button id="f-submit" type="submit">Open the app →</button>
    <p class="field-error" id="f-error" role="alert" aria-live="assertive" hidden></p>
    <div class="fallback" id="f-fallback" role="group" aria-live="polite" hidden>${fallbackLinks}</div>
  </form>`
    : "";

  const successStep = hasForm
    ? html`
  <div id="success" class="step" hidden role="status" aria-live="polite">
    ${confetti()}
    <div class="success-icon" id="success-icon" aria-hidden="true">✓</div>
    <div class="success-title" id="success-title">You tipped!</div>
    <p class="success-msg">Your message is on its way to the performer's screen. Finish the payment in <span id="success-app">the app</span> to complete it — you can close this page once you're done.</p>
    <div id="success-queue" hidden></div>
    <button type="button" class="success-again" data-done>Done</button>
  </div>`
    : "";

  const turnstileScript = hasForm
    ? raw(`<script src="https://challenges.cloudflare.com/turnstile/v0/api.js" defer></script>`)
    : "";

  const noscript = hasForm
    ? html`<noscript><p style="margin-top:16px">JavaScript is off — you can still pay directly:</p>${fallbackLinks}</noscript>`
    : "";

  const page = html`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>${profile.artistName} — tip jar</title>
<link rel="icon" type="image/png" sizes="96x96" href="/favicon.png">
<style>${raw(STYLE)}</style>
</head>
<body>
<main data-methods="${JSON.stringify(offer.methods)}"${requestsAttr}>
  <div class="card">
    <header class="hdr">
      <div class="avatar" aria-hidden="true">${initials(profile.artistName)}</div>
      <div class="hdr-info">
        <h1>${profile.artistName}</h1>
        ${profile.message ? html`<div class="hdr-msg">${profile.message}</div>` : html`<div class="live"><span class="live-dot"></span>Live now</div>`}
      </div>
    </header>
    ${tabsBar}
    <div class="progress" id="progress" hidden>
      <button type="button" class="prog-arrow prog-back" id="prog-back" aria-label="Back">${CHEVRON}</button>
      <div class="prog-segs" id="prog-segs"></div>
      <span class="prog-arrow prog-spacer" aria-hidden="true">${CHEVRON}</span>
    </div>
    ${tipStep}
    ${songsStep}
    ${votesStep}
    ${detailsStep}
    ${successStep}
  </div>
  ${footer(context, profile.methods.stripeUrl !== undefined)}
</main>
${noscript}
${turnstileScript}
<script>${raw(INLINE_SCRIPT)}</script>
</body>
</html>`;

  return page.value;
}

/** Uniform page for unknown, deleted, and expired jars alike (anti-enumeration). */
export function renderNotFoundPage(): string {
  return html`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Tip jar not active — live.tips</title>
<link rel="icon" type="image/png" sizes="96x96" href="/favicon.png">
<style>${raw(STYLE)}</style>
</head>
<body>
<main>
  <div class="card">
    <h1>This tip jar isn't active</h1>
    <p class="hdr-msg" style="margin-top:8px">The link may have expired or been replaced. Ask the performer for their current QR code.</p>
  </div>
  <footer>Powered by <a href="https://live.tips" rel="noopener">live.tips</a>.</footer>
</main>
</body>
</html>`.value;
}

/** The page behind the app's demo-mode QR (/t/demo). Demo has no jar on the
 * server and its Revolut name is made up, so this page offers no form and no
 * payment link: a scan must never send money to whoever owns that name. */
export function renderDemoPage(): string {
  return html`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Demo tip jar — live.tips</title>
<link rel="icon" type="image/png" sizes="96x96" href="/favicon.png">
<style>${raw(STYLE)}</style>
</head>
<body>
<main>
  <div class="card">
    <h1>The QR code works! 🎉</h1>
    <p class="hdr-msg" style="margin-top:8px">This is a demo tip jar, so there is nothing to pay here. The tips on the demo stage are simulated.</p>
    <p class="hdr-msg" style="margin-top:8px">With a real tip jar, fans who scan the code choose an amount, leave a name and a message, and pay the performer directly.</p>
    <p class="fallback"><a href="https://live.tips/app/">Set up your own tip jar</a></p>
  </div>
  <footer>Powered by <a href="https://live.tips" rel="noopener">live.tips</a> · <a href="${PRIVACY_URL}" rel="noopener">Privacy</a> · <a href="${TERMS_URL}" rel="noopener">Terms</a></footer>
</main>
</body>
</html>`.value;
}

let cspCache: string | null = null;

/** CSP for tip pages — inline-script hash computed from the real constant. */
export function tipPageCsp(): string {
  if (cspCache === null) {
    const hash = createHash("sha256").update(INLINE_SCRIPT, "utf8").digest("base64");
    cspCache = [
      "default-src 'none'",
      `script-src 'sha256-${hash}' https://challenges.cloudflare.com`,
      "frame-src https://challenges.cloudflare.com",
      "style-src 'unsafe-inline'",
      "connect-src 'self' https://challenges.cloudflare.com",
      "img-src 'self' data:",
      "base-uri 'none'",
      "form-action 'self'",
      "frame-ancestors 'none'",
    ].join("; ");
  }
  return cspCache;
}

/** Exported for the test that guards the "static script" invariant. */
export const _inlineScriptForTests = INLINE_SCRIPT;
