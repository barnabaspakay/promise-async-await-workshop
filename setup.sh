#!/usr/bin/env bash
#
# setup.sh — builds the "Post Explorer" livecoding repo with cumulative branches.
#
#   main      → all 5 segments complete (mentor reference)
#   start     → skeleton only (where the class begins)
#   segment-1 → skeleton + segment 1   (catch-up before segment 2)
#   segment-2 → + segment 2            (catch-up before segment 3)
#   segment-3 → + segment 3            (catch-up before segment 4)
#   segment-4 → + segment 4            (catch-up before segment 5)
#
# Each branch is a full, runnable snapshot — not a diff.
# Run from an empty directory:  ./setup.sh

set -e

# ---------------------------------------------------------------------------
# File writers. index.html is identical on every branch, so we only write it
# once (on main) and let the branches inherit it.
# ---------------------------------------------------------------------------

write_index () {
cat > index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <title>Post Explorer — Promises &amp; async/await</title>
    <style>
      body {
        font-family: system-ui, sans-serif;
        max-width: 640px;
        margin: 2rem auto;
        padding: 0 1rem;
      }
      button {
        margin: 0.25rem 0.25rem 0.25rem 0;
        padding: 0.5rem 0.75rem;
        cursor: pointer;
      }
      #output {
        margin-top: 1rem;
        padding: 1rem;
        border: 1px solid #ccc;
        border-radius: 8px;
        min-height: 3rem;
        white-space: pre-wrap;
      }
    </style>
  </head>
  <body>
    <h1>Post Explorer</h1>

    <!-- Segment 1: fetch one post with a .then() chain -->
    <button id="btn-then">Get Post (.then)</button>

    <!-- Segment 2: watch a Promise go from pending to fulfilled -->
    <button id="btn-promise">Promise Demo</button>

    <!-- Segment 3: the same fetch, rewritten with async/await -->
    <button id="btn-async">Get Post (async/await)</button>

    <!-- Segment 4: handle errors (missing post, non-OK response) -->
    <button id="btn-safe">Get Post #999 (safe)</button>

    <!-- Segment 5: many posts — one after another vs all at once -->
    <button id="btn-sequential">5 Posts (sequential)</button>
    <button id="btn-parallel">5 Posts (parallel)</button>

    <div id="output">Click a button…</div>

    <!-- Open the DevTools console — a lot of the learning happens there. -->
    <script src="app.js"></script>
  </body>
</html>
HTML
}

# Shared top of app.js (constants + helper).
APP_HEADER='// Post Explorer — fetch, Promises, async/await
// API: https://jsonplaceholder.typicode.com  (no key needed)
//
// Keep the DevTools console open the whole session.

const API = "https://jsonplaceholder.typicode.com";
const output = document.getElementById("output");

// Tiny helper: put text (or an object) into the output box.
function show(content) {
  output.textContent =
    typeof content === "string" ? content : JSON.stringify(content, null, 2);
}
'

# Shared bottom of app.js (button wiring — same on every branch).
APP_WIRING='
// --- Wiring: connect the buttons to the functions above ---
document.getElementById("btn-then").addEventListener("click", getPostWithThen);
document.getElementById("btn-promise").addEventListener("click", promiseDemo);
document.getElementById("btn-async").addEventListener("click", getPostWithAsync);
document.getElementById("btn-safe").addEventListener("click", () => getPostSafe(999));
document.getElementById("btn-sequential").addEventListener("click", () => getPostsSequential([1, 2, 3, 4, 5]));
document.getElementById("btn-parallel").addEventListener("click", () => getPostsParallel([1, 2, 3, 4, 5]));
'

# --- The five segment blocks, in EMPTY (skeleton) form ---

S1_EMPTY='
// ---------------------------------------------------------------------------
// SEGMENT 1 — fetch returns a Promise. Get ONE post using a .then() chain.
// Goal: turn fetch(...) into an actual post object on the screen.
// ---------------------------------------------------------------------------
function getPostWithThen() {
  // TODO: call fetch, turn the Response into JSON, then show the post
}
'

S2_EMPTY='
// ---------------------------------------------------------------------------
// SEGMENT 2 — What IS a Promise? Watch one go from pending to fulfilled.
// Goal: build a Promise by hand and see how its value flows through .then().
// ---------------------------------------------------------------------------
function promiseDemo() {
  // TODO: create a Promise that resolves after a short wait; observe its states
}
'

S3_EMPTY='
// ---------------------------------------------------------------------------
// SEGMENT 3 — Same job as Segment 1, rewritten with async/await.
// Goal: see that async/await is the SAME promises, written differently.
// ---------------------------------------------------------------------------
async function getPostWithAsync() {
  // TODO: await the fetch, await the .json(), then show the post
}
'

S4_EMPTY='
// ---------------------------------------------------------------------------
// SEGMENT 4 — Things go wrong. Handle a missing post and network errors.
// Goal: check response.ok and wrap the awaits in try/catch.
// ---------------------------------------------------------------------------
async function getPostSafe(id) {
  // TODO: fetch the post, guard against non-OK responses, catch errors
}
'

S5_EMPTY='
// ---------------------------------------------------------------------------
// SEGMENT 5 — Many posts: one after another vs all at once.
// Goal: feel the difference between awaiting in a loop and Promise.all.
// ---------------------------------------------------------------------------
async function getPostsSequential(ids) {
  // TODO: await each post in turn (slow)
}

async function getPostsParallel(ids) {
  // TODO: start all the fetches, then await them together with Promise.all (fast)
}
'

# --- The five segment blocks, in COMPLETED form ---

S1_DONE='
// ---------------------------------------------------------------------------
// SEGMENT 1 — fetch returns a Promise. Get ONE post using a .then() chain.
// Goal: turn fetch(...) into an actual post object on the screen.
// ---------------------------------------------------------------------------
function getPostWithThen() {
  show("Loading…");

  const promise = fetch(`${API}/posts/1`);
  console.log("fetch gave us:", promise); // a Promise — still pending!

  promise
    .then((response) => response.json()) // .json() ALSO returns a promise
    .then((post) => show(post)); // now we finally have the data
}
'

S2_DONE='
// ---------------------------------------------------------------------------
// SEGMENT 2 — What IS a Promise? Watch one go from pending to fulfilled.
// Goal: build a Promise by hand and see how its value flows through .then().
// ---------------------------------------------------------------------------
function promiseDemo() {
  show("Watch the console for one second…");

  // A promise is an object representing a value that isn'"'"'t ready YET.
  const wait = new Promise((resolve) => {
    setTimeout(() => resolve(10), 1000); // becomes "fulfilled" with the value 10
  });

  console.log("right now:", wait); // pending — the value hasn'"'"'t arrived

  wait
    .then((value) => {
      console.log("fulfilled with:", value); // 10
      return value * 2; // whatever we RETURN becomes the next .then'"'"'s value
    })
    .then((doubled) => {
      console.log("next .then received:", doubled); // 20
      show(`Started pending → resolved to 10 → chained to ${doubled}.`);
    });
}
'

S3_DONE='
// ---------------------------------------------------------------------------
// SEGMENT 3 — Same job as Segment 1, rewritten with async/await.
// Goal: see that async/await is the SAME promises, written differently.
// ---------------------------------------------------------------------------
async function getPostWithAsync() {
  show("Loading…");

  const response = await fetch(`${API}/posts/1`); // await unwraps the promise
  const post = await response.json(); // and again here
  show(post);
}
'

S4_DONE='
// ---------------------------------------------------------------------------
// SEGMENT 4 — Things go wrong. Handle a missing post and network errors.
// Goal: check response.ok and wrap the awaits in try/catch.
// ---------------------------------------------------------------------------
async function getPostSafe(id) {
  show(`Loading post #${id}…`);

  try {
    const response = await fetch(`${API}/posts/${id}`);

    // A 404 does NOT throw — fetch only rejects on a network failure.
    // So we have to check the status ourselves.
    if (!response.ok) {
      throw new Error(`Post #${id} not found (status ${response.status})`);
    }

    const post = await response.json();
    show(post);
  } catch (error) {
    show(`Something went wrong: ${error.message}`);
  }
}
'

S5_DONE='
// ---------------------------------------------------------------------------
// SEGMENT 5 — Many posts: one after another vs all at once.
// Goal: feel the difference between awaiting in a loop and Promise.all.
// ---------------------------------------------------------------------------
async function getPostsSequential(ids) {
  show("Fetching one by one…");
  console.time("sequential");

  const posts = [];
  for (const id of ids) {
    const response = await fetch(`${API}/posts/${id}`); // each await blocks the next
    const post = await response.json();
    posts.push(post);
  }

  console.timeEnd("sequential");
  show(posts.map((p) => `#${p.id}  ${p.title}`).join("\n"));
}

async function getPostsParallel(ids) {
  show("Fetching all at once…");
  console.time("parallel");

  // Start every request first — notice we do NOT await inside the map.
  const promises = ids.map((id) =>
    fetch(`${API}/posts/${id}`).then((response) => response.json())
  );

  // Now wait for all of them together.
  const posts = await Promise.all(promises);

  console.timeEnd("parallel");
  show(posts.map((p) => `#${p.id}  ${p.title}`).join("\n"));
}
'

# write_app <s1> <s2> <s3> <s4> <s5>  — assembles app.js from the chosen blocks.
write_app () {
  printf '%s%s%s%s%s%s%s' "$APP_HEADER" "$1" "$2" "$3" "$4" "$5" "$APP_WIRING" > app.js
}

# ---------------------------------------------------------------------------
# Build the repo.
# ---------------------------------------------------------------------------

git init -q

# main — fully completed code
write_index
write_app "$S1_DONE" "$S2_DONE" "$S3_DONE" "$S4_DONE" "$S5_DONE"
git add -A && git commit -q -m "main: complete Post Explorer (all 5 segments)"
git branch -M main   # force the default branch name regardless of git config

# start — skeleton only
git checkout -q -b start
write_app "$S1_EMPTY" "$S2_EMPTY" "$S3_EMPTY" "$S4_EMPTY" "$S5_EMPTY"
git add -A && git commit -q -m "start: skeleton"

# segment-1 — skeleton + segment 1
git checkout -q -b segment-1
write_app "$S1_DONE" "$S2_EMPTY" "$S3_EMPTY" "$S4_EMPTY" "$S5_EMPTY"
git add -A && git commit -q -m "segment-1: fetch returns a Promise (.then chain)"

# segment-2 — + segment 2
git checkout -q -b segment-2
write_app "$S1_DONE" "$S2_DONE" "$S3_EMPTY" "$S4_EMPTY" "$S5_EMPTY"
git add -A && git commit -q -m "segment-2: what a Promise is (pending -> fulfilled)"

# segment-3 — + segment 3
git checkout -q -b segment-3
write_app "$S1_DONE" "$S2_DONE" "$S3_DONE" "$S4_EMPTY" "$S5_EMPTY"
git add -A && git commit -q -m "segment-3: async/await as sugar"

# segment-4 — + segment 4
git checkout -q -b segment-4
write_app "$S1_DONE" "$S2_DONE" "$S3_DONE" "$S4_DONE" "$S5_EMPTY"
git add -A && git commit -q -m "segment-4: error handling (response.ok + try/catch)"

# back to main
git checkout -q main

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo "Post Explorer repo ready. Branches created:"
echo ""
echo "  main       all 5 segments complete (mentor reference)"
echo "  start      skeleton only  <- check this out before class"
echo "  segment-1  + segment 1    (catch-up before segment 2)"
echo "  segment-2  + segment 2    (catch-up before segment 3)"
echo "  segment-3  + segment 3    (catch-up before segment 4)"
echo "  segment-4  + segment 4    (catch-up before segment 5)"
echo ""
echo "Next:  git checkout start   then open index.html with a static server"
echo "       (Live Server, or:  python3 -m http.server)"
