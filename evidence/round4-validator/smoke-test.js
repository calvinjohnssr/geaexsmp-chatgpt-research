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
   total and ONE Cash App action for the whole order.
   Decisions batch 2 (Austin, Dec 20, 2026; AUSTIN-DECISIONS-2.md):
   D9 — the note format is AMENDED (FIX-PACK (d) Variant A): every
   note line carries the order's unique code as a fifth segment,
   "GEAEXSMP | <name> | <product> | <amount> | GX-XXXXXX"; the
   code is generated at review, frozen with it, shown in the
   review panel and printed again in the pay panel; an edit
   regenerates review and code. D7 — the Shop Discord field is
   REMOVED (FIX-PACK (c) Option 1): the shop collects no Discord
   username, and the pay panel carries the ticket-recognition
   line instead (this supersedes the B2d field checks below,
   which were correct under the owner's earlier instruction).
   D14 — both review panels carry the purchase-history sentence
   (FIX-PACK (b) primary wording). */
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
  // Decisions batch 2, D7 Option 1: the Discord field is GONE —
  // the shop collects no Discord username at all.
  check("owner D7: shop collects no Discord username (field removed)",
    d.getElementById("discordName") === null);
  click(d.getElementById("reviewButton"));
  check("shop: checkout completes and review opens",
    d.getElementById("reviewPanel").hidden === false);
  const note = d.getElementById("notePreview").textContent;
  // D9: the order code — GX- + 6 chars from the 31-char
  // unambiguous alphabet (A-H, J-K, M-N, P-Z, 2-9).
  const codeMatch = note.match(/GX-[A-HJ-KM-NP-Z2-9]{6}/);
  check("shop D9: an order code is generated at review", !!codeMatch);
  const orderCode = codeMatch && codeMatch[0];
  check("shop D9: note VIP line exact (amended five-segment format)",
    note.includes("GEAEXSMP | Bedrock Player One | VIP | $9.99 | " + orderCode));
  check("shop D9: note MVP line exact (same code on every line)",
    note.includes("GEAEXSMP | Bedrock Player One | MVP | $15.00 | " + orderCode));
  check("shop D9: every note line matches the amended format",
    note.trim().split("\n").every((l) =>
      /^GEAEXSMP \| .+ \| (VIP|MVP|Champion) \| \$\d+\.\d{2} \| GX-[A-HJ-KM-NP-Z2-9]{6}$/.test(l)));
  check("shop D9: an old-format (four-segment) note line is absent",
    !/^GEAEXSMP \| .+ \| (VIP|MVP|Champion) \| \$\d+\.\d{2}$/m.test(note));
  check("shop D9: order reference shown in the review panel",
    d.getElementById("orderCodeValue").textContent === orderCode &&
    norm(d.getElementById("orderRef").textContent).includes("Your order reference"));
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
  check("shop D14: purchase-history sentence in the review panel",
    reviewText.includes("Your purchase history is kept in a private register") &&
    reviewText.includes("transaction ID or order reference"));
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
    d.getElementById("paySummary").textContent.includes("GEAEXSMP | Bedrock Player One | VIP | $9.99 | " + orderCode) &&
    d.getElementById("paySummary").textContent.includes("$24.99"));
  check("shop D9: order code printed again in the pay panel (frozen from review)",
    d.getElementById("payOrderCodeValue").textContent === orderCode);
  check("shop D7: ticket-recognition thanks line in the pay panel",
    norm(d.getElementById("payPanel").textContent).includes("Want a thank-you shout-out?"));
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
  // D9: the preview note already carries the order code (the
  // donate flow shows the note before review; the code is
  // generated when the note becomes complete and frozen at
  // review).
  const dNote = d.getElementById("notePreview").textContent;
  const dCodeMatch = dNote.match(/GX-[A-HJ-KM-NP-Z2-9]{6}/);
  check("donate D9: an order code is generated for the note", !!dCodeMatch);
  const dCode = dCodeMatch && dCodeMatch[0];
  check("donate: note preview approved format (amended, with code)",
    dNote === "GEAEXSMP | Steve Bedrock | Donation | $25 | " + dCode);
  check("donate: selected state", btn25.classList.contains("selected") && btn25.getAttribute("aria-pressed") === "true");
  click(d.getElementById("reviewButton"));
  check("donate: review panel shown", d.getElementById("reviewPanel").hidden === false);
  check("donate: review note exact (same frozen code)",
    d.getElementById("reviewNote").textContent === "GEAEXSMP | Steve Bedrock | Donation | $25 | " + dCode);
  check("donate D9: order reference shown in the review panel",
    d.getElementById("orderCodeValue").textContent === dCode &&
    norm(d.getElementById("orderRef").textContent).includes("Your order reference"));
  const reviewText = norm(d.getElementById("reviewPanel").textContent);
  check("donate: disclosure 'not a payment'", reviewText.includes("Opening Cash App is not a payment"));
  check("donate: disclosure no timeframe", reviewText.includes("No timeframe is promised"));
  check("donate D14: purchase-history sentence in the review panel",
    reviewText.includes("Your purchase history is kept in a private register") &&
    reviewText.includes("transaction ID or order reference"));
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
    d.getElementById("paySummary").textContent.includes("GEAEXSMP | Steve Bedrock | Donation | $25 | " + dCode));
  check("donate D9: order code printed again in the pay panel (frozen from review)",
    d.getElementById("payOrderCodeValue").textContent === dCode);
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
  // v4.8 (decisions batch 3, Pick 3): the console steps name
  // the three owner-approved friend-bot gamertags, and the
  // superseded generic line from before publication was
  // approved is gone (validator JOIN-01 is the static leg).
  for (const tag of ["GNCJoin", "GNetworkConnect", "JoinGSN"])
    check("home: friend-bot gamertag " + tag, home.includes(tag));
  check("home: generic gamertag line gone",
        !home.includes("bot names are pinned in"));
  // v4.8 (decisions batch 3, CNT-01 static leg): the official
  // support email appears on both flow pages.
  check("shop: support email present",
        fs.readFileSync(BASE + "shop/index.html", "utf8")
          .includes("support@geaexsmp.net"));
  check("donate: support email present",
        fs.readFileSync(BASE + "donate/index.html", "utf8")
          .includes("support@geaexsmp.net"));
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
  const err = d.getElementById("errorMessage");
  const review = d.getElementById("reviewPanel");
  const setVal = (el, v) => { el.value = v; el.dispatchEvent(new w.Event("input", { bubbles: true })); };
  click(d.querySelector('[data-add="VIP"]'));
  setVal(name, "Bad|Name");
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
  // Decisions batch 2 (D9 freeze rule): capture the reviewed
  // code, edit the name — the review is invalidated — and the
  // re-review carries a FRESH code (any edit regenerates review
  // and code, FIX-PACK (d)).
  const frozenCode = d.getElementById("orderCodeValue").textContent;
  setVal(name, "Bedrock Player Two");
  check("cg03 shop: editing name after review invalidates it", review.hidden === true);
  click(d.getElementById("reviewButton"));
  check("cg03 shop: re-review after edit works", !review.hidden);
  check("shop D9: re-review after an edit regenerates the order code",
    d.getElementById("orderCodeValue").textContent !== frozenCode &&
    /GX-[A-HJ-KM-NP-Z2-9]{6}/.test(d.getElementById("orderCodeValue").textContent));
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

/* ---------- Owner corrections (AUSTIN-CLAUDE-GITHUB-ROUND.md B2a/B2b;
   B2d superseded by decisions batch 2 / D7 Option 1) ---------- */
{
  const w = await load("shop/index.html");
  const d = w.document;
  const vis = visibleText(d);
  check("owner D7: no Discord field or recognition label remains on the shop page",
    d.getElementById("discordName") === null &&
    !vis.includes("Discord username (optional") &&
    !vis.includes("so we can thank you"));
  check("owner D7: ticket-recognition thanks line present on the shop page",
    vis.includes("Want a thank-you shout-out?"));
  check("owner B2a: repeat-rank rule stated in the ranks section",
    vis.includes("already own a rank") && vis.includes("repeat") && vis.includes("be fulfilled"));
  check("owner B2a: gift guidance present (friend's exact name; gifting coming)",
    vis.includes("Buying for a friend?") && vis.includes("gifting support is coming"));
  click(d.querySelector('[data-add="Champion"]'));
  d.getElementById("minecraftName").value = "Steve Bedrock";
  click(d.getElementById("reviewButton"));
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

/* ---------- Accessibility defect fixes (FIX-PACK (e); QA-REPORT.md DEFECT-1..4) ----------
   Deployed Dec 20, 2026 on Calvin's order ("Ship the 4 accessibility
   defect fixes now"). DEFECT-1: checkout inputs carry real
   <label for> elements. DEFECT-2: #errorMessage is role="alert".
   DEFECT-3: flow-panel headings are h2 (no h1->h3 skip).
   DEFECT-4: the three rank buttons have distinct accessible names.
   Plus FIX-PACK (e) item 5: focus moves to the panel heading when a
   flow panel opens. */
function headingOrderOk(d) {
  const levels = [...d.querySelectorAll("h1,h2,h3,h4,h5,h6")].map((h) => +h.tagName[1]);
  if (!levels.length || levels[0] !== 1) return false;
  for (let i = 1; i < levels.length; i++) if (levels[i] > levels[i - 1] + 1) return false;
  return true;
}
{
  const w = await load("shop/index.html");
  const d = w.document;
  const mcLabel = d.querySelector('label[for="minecraftName"]');
  check("a11y shop: minecraftName label resolves to the input",
    !!mcLabel && mcLabel.control === d.getElementById("minecraftName"));
  check("a11y shop: no Discord input or label (D7 Option 1 field removal)",
    d.getElementById("discordName") === null &&
    d.querySelector('label[for="discordName"]') === null);
  check("a11y shop: error region is role=alert",
    d.getElementById("errorMessage").getAttribute("role") === "alert");
  const names = [...d.querySelectorAll("[data-add]")].map((b) => b.getAttribute("aria-label"));
  check("a11y shop: rank buttons have distinct accessible names",
    JSON.stringify(names) === JSON.stringify(["Add VIP to cart", "Add MVP to cart", "Add Champion to cart"]));
  check("a11y shop: no heading level skip", headingOrderOk(d));
  check("a11y shop: flow panels use h2, not h3",
    d.querySelectorAll(".flow-panel h2").length === 2 && d.querySelectorAll(".flow-panel h3").length === 0);
  click(d.querySelector('[data-add="VIP"]'));
  d.getElementById("minecraftName").value = "Focus Tester";
  click(d.getElementById("reviewButton"));
  check("a11y shop: focus moves to the review heading when the panel opens",
    d.activeElement === d.querySelector("#reviewPanel h2"));
  click(d.getElementById("payButton"));
  check("a11y shop: focus moves to the pay heading when the panel opens",
    d.activeElement === d.querySelector("#payPanel h2"));
}
{
  const w = await load("donate/index.html");
  const d = w.document;
  const mcLabel = d.querySelector('label[for="minecraftName"]');
  check("a11y donate: minecraftName label resolves to the input",
    !!mcLabel && mcLabel.control === d.getElementById("minecraftName"));
  check("a11y donate: error region is role=alert",
    d.getElementById("errorMessage").getAttribute("role") === "alert");
  check("a11y donate: no heading level skip", headingOrderOk(d));
  check("a11y donate: flow panels use h2, not h3",
    d.querySelectorAll(".flow-panel h2").length === 2 && d.querySelectorAll(".flow-panel h3").length === 0);
  d.getElementById("minecraftName").value = "Focus Tester";
  d.getElementById("minecraftName").dispatchEvent(new w.Event("input", { bubbles: true }));
  click(d.querySelector('[data-amount="25"]'));
  click(d.getElementById("reviewButton"));
  check("a11y donate: focus moves to the review heading when the panel opens",
    d.activeElement === d.querySelector("#reviewPanel h2"));
  click(d.getElementById("payButton"));
  check("a11y donate: focus moves to the pay heading when the panel opens",
    d.activeElement === d.querySelector("#payPanel h2"));
}

console.log(failures === 0 ? "\nSMOKE: ALL PASS" : `\nSMOKE: ${failures} FAILURE(S)`);
process.exit(failures ? 1 : 0);
})();
