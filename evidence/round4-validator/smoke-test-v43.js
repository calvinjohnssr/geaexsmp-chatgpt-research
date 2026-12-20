/* Round 4 functional smoke test — drives the real page scripts in jsdom.
   Verifies the owner-approved live manual flow (AUSTIN-DECISIONS.md):
   exact note format, copy + clipboard fallback, exact Cash App link,
   manual-fulfillment disclosure, BNC removed, /app/ discontinued,
   approved links present, YouTube absent.
   Owner-correction round (AUSTIN-CLAUDE-GITHUB-ROUND.md, Dec 20,
   2026): B2d — the Shop Discord field is OPTIONAL and for
   recognition (thanking the buyer), so checkout must complete with
   it empty and the old purpose text must be gone; B2a — repeat
   self-purchase of a rank is blocked, so the cart caps each rank
   at one per order (this supersedes the earlier VIP x2 cart case:
   the $34.98 / "VIP x2" expectations were correct under the old
   policy and are replaced by the $24.99 capped-cart case, recorded
   in round4/CORRECTION-REPORT.md); B2b — combined payments are
   owner-approved, so the flow must present ONE combined note, ONE
   total and ONE Cash App action for the whole order. */
const fs = require("fs");
const { JSDOM, requestInterceptor } = require("/tmp/jsdomtest/node_modules/jsdom");
const BASE = "/home/hatch/workspace/geaex-project/round4/site-geaex/public/";
// v4.3 (CG-R41-02): the flow scripts are external files now
// (script-src 'self'), so jsdom needs resource loading. Every
// request is intercepted: same-origin files are served from the
// tree on disk, anything else gets an empty synthetic response
// and never reaches the network. smoke-network.js is the strict
// interception harness built on the same mechanism.
const ORIGIN = "https://calvinjohnssr.github.io/Geaex.github.io/";
const localOnly = requestInterceptor((request) => {
  const url = request.url;
  if (url.startsWith(ORIGIN)) {
    const rel = decodeURIComponent(url.slice(ORIGIN.length).split(/[?#]/)[0]);
    try {
      return new Response(fs.readFileSync(BASE + rel), { status: 200 });
    } catch {
      return new Response("", { status: 404 });
    }
  }
  return new Response("", { status: 200 });
});
const resources = { interceptors: [localOnly] };
let failures = 0;
function check(label, cond) {
  console.log((cond ? "PASS " : "FAIL ") + label);
  if (!cond) failures++;
}
async function load(page) {
  const html = fs.readFileSync(BASE + page, "utf8");
  const dom = new JSDOM(html, {
    url: ORIGIN + page,
    runScripts: "dangerously",
    resources,
    pretendToBeVisual: true,
  });
  // External scripts arrive asynchronously; wait for the load
  // event so the page's own script has executed before testing.
  await new Promise((r) => {
    if (dom.window.document.readyState === "complete") r();
    else dom.window.addEventListener("load", r);
  });
  await tick();
  dom.window.HTMLElement.prototype.scrollIntoView = function () {};
  return dom.window;
}
const click = (el) => el.dispatchEvent(new el.ownerDocument.defaultView.MouseEvent("click", { bubbles: true }));
const tick = () => new Promise((r) => setTimeout(r, 30));
const norm = (s) => (s || "").replace(/\s+/g, " ");
function visibleText(doc) {
  const clone = doc.body.cloneNode(true);
  clone.querySelectorAll("script, style").forEach((n) => n.remove());
  return norm(clone.textContent);
}

(async () => {

/* ---------- SHOP ---------- */
{
  const w = await load("shop/index.html");
  const d = w.document;
  check("shop: no crate add buttons", d.querySelectorAll("[data-add]").length === 3);
  const addVip = d.querySelector('[data-add="VIP"]');
  click(addVip); click(addVip);
  check("owner B2a: adding the same rank twice is capped at one",
    d.getElementById("cartTotal").textContent === "$9.99");
  check("owner B2a: cap notice explains the repeat-rank rule",
    /already in your cart/.test(d.getElementById("errorMessage").textContent));
  click(d.querySelector('[data-add="MVP"]'));
  check("shop: cart total $24.99", d.getElementById("cartTotal").textContent === "$24.99");
  check("shop: cart rows = 2", d.querySelectorAll(".cart-row").length === 2);
  check("owner B2a: plus button disabled at the per-rank cap",
    d.querySelectorAll(".cart-row")[0].querySelectorAll(".qty-btn")[1].disabled === true);
  check("shop: no tax wording in cart", !/tax/i.test(norm(d.querySelector(".donation-card").textContent).replace("No tax is added", "")));
  click(d.getElementById("reviewButton"));
  check("shop: review blocked without name", d.getElementById("errorMessage").style.display === "block");
  d.getElementById("minecraftName").value = "Bedrock Player One";
  // Owner correction B2d: the Discord field is left EMPTY here —
  // checkout must still complete (recognition/thanks only).
  click(d.getElementById("reviewButton"));
  check("owner B2d: checkout completes with the Discord field empty",
    d.getElementById("reviewPanel").hidden === false);
  const note = d.getElementById("notePreview").textContent;
  check("shop: note VIP line exact", note.includes("GEAEXSMP | Bedrock Player One | VIP | $9.99"));
  check("shop: note MVP line exact", note.includes("GEAEXSMP | Bedrock Player One | MVP | $15.00"));
  check("owner B2b: one combined note lists the whole order",
    note.trim().split("\n").length === 2 &&
    d.getElementById("reviewSummary").textContent.includes("One payment, one note") &&
    d.getElementById("reviewSummary").textContent.includes("$24.99"));
  check("owner B2b: exactly one Cash App action for the whole order",
    d.querySelectorAll('a[href="https://cash.app/$iiGeaex"]').length === 1);
  const reviewText = norm(d.getElementById("reviewPanel").textContent);
  check("shop: disclosure 'not a payment'", reviewText.includes("Opening Cash App is not a payment"));
  check("shop: disclosure manual + no timeframe", reviewText.includes("Fulfillment is manual") && reviewText.includes("No timeframe is promised"));
  check("shop: disclosure Discord support", reviewText.includes("Discord tickets"));
  check("shop: copy fallback text present", d.getElementById("copyResult").textContent.includes("select the note text above"));
  const pay = d.getElementById("payButton");
  check("shop: Cash App link exact", pay.getAttribute("href") === "https://cash.app/$iiGeaex");
  check("shop: Cash App opens new tab", pay.getAttribute("target") === "_blank");
  click(d.getElementById("copyNoteButton"));
  await tick();
  check("shop: copy fallback engages when clipboard unavailable",
    d.getElementById("copyResult").textContent.includes("manually"));
  click(pay);
  check("shop: pay panel shown after opening Cash App", d.getElementById("payPanel").hidden === false);
  check("shop: pay panel repeats note + total",
    d.getElementById("paySummary").textContent.includes("GEAEXSMP | Bedrock Player One | VIP | $9.99") &&
    d.getElementById("paySummary").textContent.includes("$24.99"));
  const minusBtns = d.querySelectorAll(".qty-btn");
  click(minusBtns[0]);
  check("shop: VIP removed at qty 0", d.querySelectorAll(".cart-row").length === 1);
}

/* ---------- DONATE ---------- */
{
  const w = await load("donate/index.html");
  const d = w.document;
  check("donate: BNC toggle gone", d.getElementById("bncToggle") === null);
  check("donate: no BNC in visible text", !visibleText(d).includes("BNC"));
  check("donate: no Discord field collected", d.getElementById("discordName") === null);
  check("donate: approved purpose sentence present",
    visibleText(d).includes("Donations help cover the costs of running GEAEXSMP."));
  const btn25 = d.querySelector('[data-amount="25"]');
  check("donate: amount buttons enabled", !btn25.disabled);
  click(d.getElementById("reviewButton"));
  check("donate: review blocked without name", d.getElementById("errorMessage").style.display === "block");
  d.getElementById("minecraftName").value = "Steve Bedrock";
  d.getElementById("minecraftName").dispatchEvent(new w.Event("input", { bubbles: true }));
  click(btn25);
  check("donate: note preview approved format",
    d.getElementById("notePreview").textContent === "GEAEXSMP | Steve Bedrock | Donation | $25");
  check("donate: selected state", btn25.classList.contains("selected") && btn25.getAttribute("aria-pressed") === "true");
  click(d.getElementById("reviewButton"));
  check("donate: review panel shown", d.getElementById("reviewPanel").hidden === false);
  check("donate: review note exact", d.getElementById("reviewNote").textContent === "GEAEXSMP | Steve Bedrock | Donation | $25");
  const reviewText = norm(d.getElementById("reviewPanel").textContent);
  check("donate: disclosure 'not a payment'", reviewText.includes("Opening Cash App is not a payment"));
  check("donate: disclosure no timeframe", reviewText.includes("No timeframe is promised"));
  check("donate: copy fallback text present", d.getElementById("copyResult").textContent.includes("select the note text above"));
  const pay = d.getElementById("payButton");
  check("donate: Cash App link exact", pay.getAttribute("href") === "https://cash.app/$iiGeaex");
  click(d.getElementById("copyNoteButton"));
  await tick();
  check("donate: copy fallback engages when clipboard unavailable",
    d.getElementById("copyResult").textContent.includes("manually"));
  click(pay);
  check("donate: pay panel shown", d.getElementById("payPanel").hidden === false);
  check("donate: pay summary repeats note",
    d.getElementById("paySummary").textContent.includes("GEAEXSMP | Steve Bedrock | Donation | $25"));
}

/* ---------- APP (discontinued) ---------- */
{
  const html = fs.readFileSync(BASE + "app/index.html", "utf8");
  check("app: discontinued notice", html.includes("DISCONTINUED"));
  check("app: no LinkShare storage key", !html.includes("geaexsmp-linkshare"));
  check("app: no localStorage code", !html.includes("localStorage"));
  check("app: no scripts at all", !html.includes("<script"));
  check("app: links home", html.includes('href="../"'));
}

/* ---------- HOME + site-wide ---------- */
{
  const home = fs.readFileSync(BASE + "index.html", "utf8");
  const required = [
    "https://facebook.com/groups/1826339348418647/",
    "https://facebook.com/profile.php?id=1428018050398989",
    "https://minecraftservers.org/vote/696685",
    "https://minecraft-server-list.com/server/525280/",
    "https://www.minerank.com/geaexsmp/vote",
    "https://rules.geaexsmp.net/",
    "https://geaexsmp.net/legal",
    "https://discord.gg/CfHrTwzwsQ",
    "https://shop.geaexsmp.net/",
    "https://map.geaexsmp.net/",
    "https://status.geaexsmp.net/",
  ];
  for (const u of required) check("home: approved link " + u, home.includes(u));
  check("home: no LinkShare card", !home.includes("LinkShare"));
  // v4.3: the status script is an external file now (CSP
  // script-src 'self'); the LAST CHECKED language lives in
  // assets/home.js, so the assertion reads page + script together.
  const homeJs = fs.readFileSync(BASE + "assets/home.js", "utf8");
  check("home: status last-checked language", (home + homeJs).includes("LAST CHECKED"));
  for (const p of ["index.html", "shop/index.html", "donate/index.html", "app/index.html", "404.html"]) {
    const h = fs.readFileSync(BASE + p, "utf8");
    check("site: no YouTube in " + p, !/youtube/i.test(h));
    check("site: no PAYMENTS DISABLED in " + p, !h.includes("PAYMENTS DISABLED"));
    check("site: banner current in " + p, h.includes("DEVELOPMENT PREVIEW") && h.includes("PAYMENTS LIVE (MANUAL FULFILLMENT)"));
  }
}

/* ---------- CG-R4-03 hardening (v4.1): input validation + review freeze ---------- */
{
  const w = await load("shop/index.html");
  const d = w.document;
  const name = d.getElementById("minecraftName");
  const discord = d.getElementById("discordName");
  const err = d.getElementById("errorMessage");
  const review = d.getElementById("reviewPanel");
  const setVal = (el, v) => { el.value = v; el.dispatchEvent(new w.Event("input", { bubbles: true })); };
  click(d.querySelector('[data-add="VIP"]'));
  setVal(name, "Bad|Name");
  setVal(discord, "someone");
  click(d.getElementById("reviewButton"));
  check("cg03 shop: delimiter in name rejected", review.hidden && /cannot contain/.test(err.textContent));
  // (A newline cannot be used here: single-line <input> value
  // sanitization strips \n in jsdom and real browsers alike, so it
  // can never reach the note. \x07 is not stripped and stands in
  // for the control-character class the regex rejects.)
  setVal(name, "Bad\x07Name");
  click(d.getElementById("reviewButton"));
  check("cg03 shop: control character in name rejected", review.hidden && /cannot contain/.test(err.textContent));
  setVal(name, "Bedrock Player One");
  click(d.getElementById("reviewButton"));
  check("cg03 shop: spaced Bedrock name reviews fine", !review.hidden);
  setVal(discord, "someoneelse");
  check("cg03 shop: editing Discord after review invalidates it", review.hidden === true);
  click(d.getElementById("reviewButton"));
  check("cg03 shop: re-review after edit works", !review.hidden);
  click(d.querySelector('[data-add="MVP"]'));
  check("cg03 shop: cart change after review invalidates it", review.hidden === true);
}
{
  const w = await load("donate/index.html");
  const d = w.document;
  const name = d.getElementById("minecraftName");
  const err = d.getElementById("errorMessage");
  const review = d.getElementById("reviewPanel");
  const setVal = (el, v) => { el.value = v; el.dispatchEvent(new w.Event("input", { bubbles: true })); };
  click(d.querySelector('[data-amount="25"]'));
  setVal(name, "Bad|Name");
  click(d.getElementById("reviewButton"));
  check("cg03 donate: delimiter in name rejected", review.hidden && /cannot contain/.test(err.textContent));
  setVal(name, "Generous Player");
  click(d.getElementById("reviewButton"));
  check("cg03 donate: valid review opens", !review.hidden);
  setVal(name, "Generous Player Jr");
  check("cg03 donate: editing name after review invalidates it", review.hidden === true);
}

/* ---------- Owner corrections (AUSTIN-CLAUDE-GITHUB-ROUND.md B2a/B2b/B2d) ---------- */
{
  const w = await load("shop/index.html");
  const d = w.document;
  const vis = visibleText(d);
  check("owner B2d: recognition label present on shop page",
    vis.includes("Discord username (optional") && vis.includes("so we can thank you"));
  check("owner B2d: Discord input is not marked required",
    d.getElementById("discordName").required === false);
  check("owner B2a: repeat-rank rule stated in the ranks section",
    vis.includes("already own a rank") && vis.includes("repeat") && vis.includes("be fulfilled"));
  check("owner B2a: gift guidance present (friend's exact name; gifting coming)",
    vis.includes("Buying for a friend?") && vis.includes("gifting support is coming"));
  // A filled Discord field still works and is echoed in the summary.
  click(d.querySelector('[data-add="Champion"]'));
  d.getElementById("minecraftName").value = "Steve Bedrock";
  d.getElementById("discordName").value = "thankme";
  click(d.getElementById("reviewButton"));
  check("owner B2d: filled Discord still reviews, handle echoed in summary",
    d.getElementById("reviewPanel").hidden === false &&
    d.getElementById("reviewSummary").textContent.includes("(Discord: thankme)"));
  check("owner B2a: repeat-rank rule repeated in the checkout review",
    norm(d.getElementById("reviewPanel").textContent).includes("repeat self-purchases"));
  // The superseded Round 4 purpose text is gone from the whole tree.
  const treeFiles = ["index.html", "shop/index.html", "donate/index.html",
                     "app/index.html", "404.html", "assets/design.css"];
  for (const p of treeFiles) {
    const h = fs.readFileSync(BASE + p, "utf8");
    check("owner B2d: old purpose text absent from " + p,
      !h.includes("Collected for one purpose only") &&
      !h.includes("contact you about fulfilling your order"));
  }
}

console.log(failures === 0 ? "\nSMOKE: ALL PASS" : `\nSMOKE: ${failures} FAILURE(S)`);
process.exit(failures ? 1 : 0);
})();
