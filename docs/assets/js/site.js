/*
 * RQ-WEB-004 / RQ-WEB-001 / DEC-WEB-003
 * Language selection and mobile navigation of the product website. Vanilla JavaScript, no dependency,
 * no network request. Loaded synchronously in <head> so that the language is applied before the first
 * paint; the listeners are attached once the document is parsed.
 */
(function () {
  'use strict';

  // RQ-WEB-004 / DEC-WEB-003: supported languages, default and storage key.
  var SUPPORTED_LANGUAGES = ['en', 'fr'];
  var DEFAULT_LANGUAGE = 'en';
  var FRENCH_PREFIX = 'fr';
  // RQ-NFR-008 / DEC-NFR-028: storage key kept from the former product name so that
  // a returning visitor keeps the chosen language.
  var STORAGE_KEY = 'flutins.site.language';
  // RQ-NFR-008 / DEC-NFR-026: page titles name the product KasaList.
  var TITLES = {
    en: 'KasaList: private home inventory for your insurance dossier',
    fr: 'KasaList : l\u2019inventaire privé de vos biens pour votre dossier d\u2019assurance'
  };
  var ATTRIBUTE_PAIRS = [
    // [data attribute prefix, target attribute]
    ['data-alt-', 'alt'],
    ['data-aria-', 'aria-label'],
    ['data-content-', 'content']
  ];
  var NAV_OPEN_CLASS = 'is-open';
  var NAV_LABELS = {
    en: { open: 'Open the menu', close: 'Close the menu' },
    fr: { open: 'Ouvrir le menu', close: 'Fermer le menu' }
  };

  // RQ-WEB-004: read the stored choice; storage can be unavailable (private mode, file:// policies).
  function readStoredLanguage() {
    try {
      return window.localStorage.getItem(STORAGE_KEY);
    } catch (error) {
      return null;
    }
  }

  // RQ-WEB-004: remember the visitor's choice when storage is available.
  function storeLanguage(language) {
    try {
      window.localStorage.setItem(STORAGE_KEY, language);
    } catch (error) {
      /* storage unavailable: the choice lasts for this page view only */
    }
  }

  // RQ-WEB-004: stored choice first, then French when the browser language is French, else English.
  function detectLanguage() {
    var stored = readStoredLanguage();
    if (SUPPORTED_LANGUAGES.indexOf(stored) !== -1) {
      return stored;
    }
    var browserLanguage = (navigator.language || DEFAULT_LANGUAGE).toLowerCase();
    return browserLanguage.indexOf(FRENCH_PREFIX) === 0 ? FRENCH_PREFIX : DEFAULT_LANGUAGE;
  }

  // RQ-WEB-004 / DEC-WEB-003: translated attributes (alt, aria-label, meta content).
  function applyAttributes(language) {
    ATTRIBUTE_PAIRS.forEach(function (pair) {
      var source = pair[0] + language;
      document.querySelectorAll('[' + source + ']').forEach(function (element) {
        element.setAttribute(pair[1], element.getAttribute(source));
      });
    });
  }

  // RQ-WEB-004 / DEC-WEB-003: the CSS shows the [data-lang] elements matching <html lang>.
  function applyLanguage(language) {
    document.documentElement.lang = language;
    document.title = TITLES[language];
    if (document.readyState === 'loading') {
      return;
    }
    applyAttributes(language);
    document.querySelectorAll('[data-set-lang]').forEach(function (button) {
      button.setAttribute('aria-pressed', String(button.getAttribute('data-set-lang') === language));
    });
    updateNavToggleLabel();
  }

  // RQ-WEB-001: accessible label of the mobile menu button follows its state and the language.
  function updateNavToggleLabel() {
    var toggle = document.querySelector('.nav-toggle');
    if (!toggle) {
      return;
    }
    var labels = NAV_LABELS[document.documentElement.lang] || NAV_LABELS[DEFAULT_LANGUAGE];
    var expanded = toggle.getAttribute('aria-expanded') === 'true';
    toggle.setAttribute('aria-label', expanded ? labels.close : labels.open);
  }

  // RQ-WEB-001: open or close the mobile navigation panel.
  function setNavOpen(open) {
    var toggle = document.querySelector('.nav-toggle');
    var nav = document.getElementById('site-nav');
    if (!toggle || !nav) {
      return;
    }
    toggle.setAttribute('aria-expanded', String(open));
    nav.classList.toggle(NAV_OPEN_CLASS, open);
    updateNavToggleLabel();
  }

  // RQ-WEB-001 / RQ-WEB-004: wire the language buttons and the mobile menu.
  function init() {
    applyLanguage(document.documentElement.lang);

    document.querySelectorAll('[data-set-lang]').forEach(function (button) {
      button.addEventListener('click', function () {
        var language = button.getAttribute('data-set-lang');
        storeLanguage(language);
        applyLanguage(language);
      });
    });

    var toggle = document.querySelector('.nav-toggle');
    if (toggle) {
      toggle.addEventListener('click', function () {
        setNavOpen(toggle.getAttribute('aria-expanded') !== 'true');
      });
    }
    document.querySelectorAll('#site-nav a').forEach(function (link) {
      link.addEventListener('click', function () { setNavOpen(false); });
    });
    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape') {
        setNavOpen(false);
      }
    });
  }

  applyLanguage(detectLanguage());
  document.addEventListener('DOMContentLoaded', init);
})();
