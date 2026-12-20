/* GEAEXSMP network-interception smoke run (validator v4.3,
   CG-R41-02 runtime leg).
   ChatGPT's CG-R41-02 finding: a static regex cannot prove player
   identifiers cannot leave the page. This harness is the
   executable leg: it loads the REAL pages in jsdom with EVERY
   request intercepted and recorded (subresources, fetch, XHR via
   jsdom's request pipeline), instruments WebSocket / EventSource /
   sendBeacon / fetch at the window level, then drives the full
   shop and donate flows with synthetic marker identifiers.
   Assertions: every request is same-origin or a reviewed font
   host; no request URL or body carries the synthetic identifiers;
   no socket/beacon construction occurs; the only API fetch is the
   home page's same-origin status.json read (positive control —
   proves the interception sees real traffic). No request ever
   reaches the real network: the interceptor answers everything.
   Exit 0 only if all assertions pass. */
const fs = require("fs");
const { JSDOM, requestInterceptor } = require("/tmp/jsdomtest/node_modules/jsdom");
const BASE = "/home/hatch/workspace/geaex-project/round4/site-geaex/public/";
const ORIGIN = "https://calvinjohnssr.github.io/Geaex.github.io/";
const FONT_HOSTS = ["fonts.googleapis.com", "fonts.gstatic.com"];
const MARKER_NAME = "Netprobe Marker";
const MARKER_DISCORD = "netprobe_marker";

let failures = 0;
function check(label, cond, extra) {
  console.log((cond ? "PASS " : "FAIL ") + label + (extra ? " — " + extra : ""));
  if (!cond) failures++;
}
const tick = (ms) => new Promise((r) => setTimeout(r, ms || 40));

function makePage(page) {
  const requests = [];   // every pipeline request: {method, url, element}
  const apiCalls = [];   // window-level API instrumentation
  const interceptor = requestInterceptor((request, context) => {
    requests.push({
      method: request.method,
      url: request.url,
      element: context && context.element ? context.element.localName : null,
    });
    const url = request.url;
    if (url.startsWith(ORIGIN)) {
      const rel = decodeURIComponent(url.slice(ORIGIN.length).split(/[?#]/)[0]);
      try {
        return new Response(fs.readFileSync(BASE + rel), { status: 200 });
      } catch {
        return new Response("", { status: 404 });
      }
    }
    // Font hosts and anything else: synthetic empty response; the
    // request is already recorded and judged by the assertions.
    return new Response("", { status: 200 });
  });
  const html = fs.readFileSync(BASE + page, "utf8");
  const dom = new JSDOM(html, {
    url: ORIGIN + page,
    runScripts: "dangerously",
    resources: { interceptors: [interceptor] },
    pretendToBeVisual: true,
    beforeParse(window) {
      window.HTMLElement.prototype.scrollIntoView = function () {};
      const rec = (kind, detail) => apiCalls.push({ kind, detail: String(detail) });
      if (typeof window.fetch === "function") {
        const origFetch = window.fetch.bind(window);
        window.fetch = function (input, init) {
          rec("fetch", (input && input.url) || input);
          if (init && init.body) rec("fetch-body", init.body);
          return origFetch(input, init);
        };
      } else {
        window.fetch = function (input) {
          rec("fetch", (input && input.url) || input);
          return Promise.resolve(new window.Response("{}", { status: 200 }));
        };
      }
      const origOpen = window.XMLHttpRequest.prototype.open;
      window.XMLHttpRequest.prototype.open = function (method, url) {
        rec("xhr", method + " " + url);
        return origOpen.apply(this, arguments);
      };
      const origSend = window.XMLHttpRequest.prototype.send;
      window.XMLHttpRequest.prototype.send = function (body) {
        if (body) rec("xhr-body", body);
        return origSend.apply(this, arguments);
      };
      window.WebSocket = class {
        constructor(url) { rec("websocket", url); this.url = url; }
        send(body) { rec("websocket-body", body); }
        close() {}
      };
      window.EventSource = class {
        constructor(url) { rec("eventsource", url); this.url = url; }
        close() {}
      };
      if (window.navigator) {
        window.navigator.sendBeacon = function (url, body) {
          rec("beacon", url);
          if (body) rec("beacon-body", body);
          return true;
        };
      }
    },
  });
  return { dom, requests, apiCalls };
}

async function ready(dom) {
  await new Promise((r) => {
    if (dom.window.document.readyState === "complete") r();
    else dom.window.addEventListener("load", r);
  });
  await tick(60);
}

function judge(pageLabel, requests, apiCalls) {
  const external = requests.filter((r) => {
    if (r.url.startsWith(ORIGIN)) return false;
    try {
      return !FONT_HOSTS.includes(new URL(r.url).hostname);
    } catch { return true; }
  });
  check(`${pageLabel}: no non-allowlisted external requests`,
    external.length === 0,
    external.map((r) => r.url).join(", ") || `${requests.length} requests, all same-origin/font`);
  const blob = JSON.stringify(requests) + JSON.stringify(apiCalls);
  check(`${pageLabel}: synthetic identifiers never appear in any request`,
    !blob.includes(MARKER_NAME) && !blob.includes("Netprobe%20Marker") &&
    !blob.includes(MARKER_DISCORD));
  const sockets = apiCalls.filter((c) =>
    ["websocket", "eventsource", "beacon"].includes(c.kind));
  check(`${pageLabel}: no WebSocket/EventSource/sendBeacon use`,
    sockets.length === 0, sockets.map((s) => s.kind + " " + s.detail).join(", "));
  const badApi = apiCalls.filter((c) => {
    if (c.kind === "fetch" || c.kind === "xhr") {
      const url = c.kind === "xhr" ? c.detail.split(" ")[1] : c.detail;
      return !(url.startsWith(ORIGIN) || !/^[a-z]+:/i.test(url) && !url.startsWith("//"));
    }
    return false;
  });
  check(`${pageLabel}: every fetch/XHR destination is same-origin`,
    badApi.length === 0, badApi.map((c) => c.detail).join(", "));
}

(async () => {
  /* ---------- HOME: positive control (status.json fetch) ------- */
  {
    const { dom, requests, apiCalls } = makePage("index.html");
    await ready(dom);
    await tick(120);
    const statusFetch = apiCalls.some((c) =>
      c.kind === "fetch" && /status\.json/.test(c.detail)) ||
      requests.some((r) => /status\.json/.test(r.url));
    check("home: positive control — the same-origin status.json read really happened",
      statusFetch);
    judge("home", requests, apiCalls);
    const csp = dom.window.document.querySelector(
      'meta[http-equiv="Content-Security-Policy"]');
    check("home: CSP meta present with connect-src 'self'",
      !!csp && csp.getAttribute("content").includes("connect-src 'self'"));
  }

  /* ---------- SHOP: full flow with synthetic identifiers ------- */
  {
    const { dom, requests, apiCalls } = makePage("shop/index.html");
    await ready(dom);
    const d = dom.window.document;
    const click = (el) => el.dispatchEvent(
      new dom.window.MouseEvent("click", { bubbles: true }));
    click(d.querySelector('[data-add="VIP"]'));
    click(d.querySelector('[data-add="MVP"]'));
    d.getElementById("minecraftName").value = MARKER_NAME;
    d.getElementById("discordName").value = MARKER_DISCORD;
    click(d.getElementById("reviewButton"));
    check("shop: flow completed under interception (review shown)",
      d.getElementById("reviewPanel").hidden === false);
    check("shop: note carries the synthetic name locally (DOM only)",
      d.getElementById("notePreview").textContent.includes(MARKER_NAME));
    await tick(80);
    judge("shop", requests, apiCalls);
  }

  /* ---------- DONATE: full flow -------------------------------- */
  {
    const { dom, requests, apiCalls } = makePage("donate/index.html");
    await ready(dom);
    const d = dom.window.document;
    const click = (el) => el.dispatchEvent(
      new dom.window.MouseEvent("click", { bubbles: true }));
    d.getElementById("minecraftName").value = MARKER_NAME;
    click(d.querySelector('[data-amount="25"]'));
    click(d.getElementById("reviewButton"));
    check("donate: flow completed under interception (review shown)",
      d.getElementById("reviewPanel").hidden === false);
    await tick(80);
    judge("donate", requests, apiCalls);
  }

  /* ---------- CSP present on every page ------------------------- */
  for (const p of ["index.html", "shop/index.html", "donate/index.html",
                   "app/index.html", "404.html"]) {
    const h = fs.readFileSync(BASE + p, "utf8");
    check("csp: meta present in " + p,
      h.includes('http-equiv="Content-Security-Policy"') &&
      h.includes("connect-src 'self'") && h.includes("form-action 'self'"));
  }

  console.log(failures === 0 ? "\nNETWORK SMOKE: ALL PASS"
                             : `\nNETWORK SMOKE: ${failures} FAILURE(S)`);
  process.exit(failures ? 1 : 0);
})();
