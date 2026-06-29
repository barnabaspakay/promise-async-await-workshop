// Post Explorer — fetch, Promises, async/await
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

// ---------------------------------------------------------------------------
// SEGMENT 2 — What IS a Promise? Watch one go from pending to fulfilled.
// Goal: build a Promise by hand and see how its value flows through .then().
// ---------------------------------------------------------------------------
function promiseDemo() {
  show("Watch the console for one second…");

  // A promise is an object representing a value that isn't ready YET.
  const wait = new Promise((resolve) => {
    setTimeout(() => resolve(10), 1000); // becomes "fulfilled" with the value 10
  });

  console.log("right now:", wait); // pending — the value hasn't arrived

  wait
    .then((value) => {
      console.log("fulfilled with:", value); // 10
      return value * 2; // whatever we RETURN becomes the next .then's value
    })
    .then((doubled) => {
      console.log("next .then received:", doubled); // 20
      show(`Started pending → resolved to 10 → chained to ${doubled}.`);
    });
}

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

// --- Wiring: connect the buttons to the functions above ---
document.getElementById("btn-then").addEventListener("click", getPostWithThen);
document.getElementById("btn-promise").addEventListener("click", promiseDemo);
document.getElementById("btn-async").addEventListener("click", getPostWithAsync);
document.getElementById("btn-safe").addEventListener("click", () => getPostSafe(999));
document.getElementById("btn-sequential").addEventListener("click", () => getPostsSequential([1, 2, 3, 4, 5]));
document.getElementById("btn-parallel").addEventListener("click", () => getPostsParallel([1, 2, 3, 4, 5]));
