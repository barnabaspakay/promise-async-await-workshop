# Session Brief — Fetch, Promises & async/await

*Mentor-facing. Web Module, Week 2. Module 2 scaffolding (less directive than M1 — let students fill gaps).*

---

## Topic & Concept

Going **under the hood** of `fetch`. Students have already *used* `fetch` to get
data, mostly by copying a `.then()` pattern. This session turns that copied
pattern into real understanding: **what a Promise actually is**, how `async/await`
is just a nicer way to write the same promises, how to handle failure, and why
the order you `await` things in changes how fast your app feels.

## Learning Goal

By the end, a student can confidently say:

- "`fetch` returns a **Promise** — an object for a value that isn't here yet."
- "A promise is **pending**, then becomes **fulfilled** (with a value) or **rejected** (with an error)."
- "`.then()` chains pass their **return value** to the next `.then()`."
- "`async/await` is the **same promises** — `await` just unwraps a promise for me."
- "I check **`response.ok`** because a 404 does *not* throw, and I wrap awaits in **try/catch**."
- "Awaiting in a loop is **sequential** (slow); `Promise.all` runs them **in parallel** (fast)."

## Prerequisites

- Functions, arrow functions, callbacks (passing a function to `addEventListener`)
- Arrays + `.map()`
- Basic objects and `JSON`
- Has used `fetch` at least once (copy-paste level is fine)
- Can open the browser DevTools console

## Estimated Duration

**~60 minutes** (5 segments + intro/wrap). Times below are guides — Segment 2 and
Segment 5 are the ones to protect if you run long; Segment 1 can be trimmed if the
class is comfortable.

## Flow Overview

| # | Segment | Focus | ~Time |
|---|---------|-------|-------|
| — | Intro framing | Why "the data isn't here yet" is the whole problem | 4 min |
| 1 | `fetch` returns a Promise | See the pending promise; the two `.then()`s | 10 min |
| 2 | What a Promise *is* | pending → fulfilled, return values flow | 12 min |
| 3 | async/await as sugar | Rewrite Segment 1's chain with `await` | 10 min |
| 4 | When it goes wrong | `response.ok`, try/catch, fetch doesn't reject on 404 | 11 min |
| 5 | Sequential vs parallel | `await` in a loop vs `Promise.all` | 12 min |
| — | Wrap-up | Recap the one-sentence mental model | 3 min |

**Setup before class:** run `./setup.sh`, then open `index.html` with Live Server
(or any static server). Have the `start` branch checked out. Keep the DevTools
**console** open and visible on the projector the entire session — half the payoff
lives there.

---

## Intro Framing *(before touching the keyboard, ~4 min)*

Draw it, don't code it. Ask: "When you call `fetch`, the data lives on a server
maybe 200ms away. JavaScript does **not** stop and wait. So what can `fetch`
possibly hand back to you *right now*, before the data exists?"

Let them guess. Land on: **a placeholder — a Promise.** "It's like a coat-check
ticket. You don't have your coat yet, but you have something that *will* get you
the coat." Everything today is about that ticket.

---

## Segment 1 — `fetch` returns a Promise

**Talking point:**
"You've all written `fetch().then().then()`. Today we find out what each piece is.
Let's start by looking at what `fetch` literally gives back — before any `.then()`."

**Coding goal:**
Implement `getPostWithThen()`. Store `fetch(...)` in a variable, `console.log` it
(it prints `Promise { <pending> }`), then attach the `.then()` chain to get JSON
and show the post.

**Question to throw at the class:**
"We call `.then()` twice. Why isn't one enough? What is `response.json()` giving
back that forces a second `.then()`?" *(Answer: `.json()` is itself async — it
returns another promise.)*

**Starting state:** skeleton — `getPostWithThen()` is empty with a TODO.

**Ending state:**
```js
function getPostWithThen() {
  show("Loading…");

  const promise = fetch(`${API}/posts/1`);
  console.log("fetch gave us:", promise); // a Promise — still pending!

  promise
    .then((response) => response.json()) // .json() ALSO returns a promise
    .then((post) => show(post));
}
```

---

## Segment 2 — What a Promise actually *is*

**Talking point:**
"Forget fetch for a minute. Let's *build* a promise ourselves with `new Promise`,
so we can watch it move from pending to fulfilled in slow motion. This is the part
that makes everything else click."

**Coding goal:**
Implement `promiseDemo()`. Create a promise that `resolve`s `10` after a
`setTimeout`. Log it immediately (pending). Then `.then()` it, log the value,
`return value * 2`, and `.then()` again to prove the returned value flows to the
next link.

**Question to throw at the class:**
"In the first `.then()` I `return value * 2`. Where does that number end up?
What would the second `.then()` receive if I *forgot* to return it?"
*(Answer: it lands in the next `.then()`; without `return`, you'd get `undefined`.)*

**Starting state:** skeleton + Segment 1 done (`branch: segment-1`).

**Ending state:**
```js
function promiseDemo() {
  show("Watch the console for one second…");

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
```

---

## Segment 3 — async/await is the same promises

**Talking point:**
"`.then()` chains get hard to read fast. There's a cleaner syntax — `async/await`.
The trick to understand: it's **not new behaviour**. It's the *exact same promises*,
just written so it reads top-to-bottom like normal code."

**Coding goal:**
Implement `getPostWithAsync()` — do the *same* thing as Segment 1, but with `await`.
Put the two versions on screen side by side and map line-to-line: each `await`
replaces one `.then()`.

**Question to throw at the class:**
"`await fetch(...)` gives me a `response` directly instead of a promise. So where
did the promise go — did it disappear? And why must the function be marked `async`?"
*(Answer: the promise is still there; `await` just pauses inside the function until
it settles, then hands you the value. `await` is only allowed inside `async`.)*

**Starting state:** skeleton + Segments 1–2 done (`branch: segment-2`).

**Ending state:**
```js
async function getPostWithAsync() {
  show("Loading…");

  const response = await fetch(`${API}/posts/1`); // await unwraps the promise
  const post = await response.json(); // and again here
  show(post);
}
```

---

## Segment 4 — When it goes wrong

**Talking point:**
"Real networks fail. Servers return 404. Right now our code assumes everything
works. Let's break it on purpose — fetch post **#999**, which doesn't exist — and
watch what happens."

**Coding goal:**
Implement `getPostSafe(id)`. First run it *without* guards and observe the trap:
a 404 still resolves successfully (`{}`, not an error). Then add the
`if (!response.ok) throw …` check and wrap everything in `try/catch`.

**Question to throw at the class:**
"We hit a 404 and our `.catch`/`catch` did **not** fire. Surprised? Why does `fetch`
treat 'page not found' as a *success*? When does fetch actually reject?"
*(Answer: fetch only rejects on network-level failure — no connection, DNS, etc.
A 404 is a perfectly successful HTTP response, so you must check `response.ok`.)*

**Starting state:** skeleton + Segments 1–3 done (`branch: segment-3`).

**Ending state:**
```js
async function getPostSafe(id) {
  show(`Loading post #${id}…`);

  try {
    const response = await fetch(`${API}/posts/${id}`);

    if (!response.ok) {
      throw new Error(`Post #${id} not found (status ${response.status})`);
    }

    const post = await response.json();
    show(post);
  } catch (error) {
    show(`Something went wrong: ${error.message}`);
  }
}
```

---

## Segment 5 — Sequential vs parallel

**Talking point:**
"Now we want five posts, not one. There are two ways to do it, and they feel
*completely* different in speed. Let's build both and time them in the console."

**Coding goal:**
Implement `getPostsSequential(ids)` first — `await` inside a `for` loop, wrapped in
`console.time`/`timeEnd`. Run it. Then `getPostsParallel(ids)` — `.map` the ids to
promises *without awaiting*, then `await Promise.all(...)`. Compare the timings.

**Question to throw at the class:**
"The sequential version took ~5× longer. What is each `await` in the loop actually
waiting for before the next request even *starts*? And in the parallel version, why
do we deliberately *not* put `await` inside the `.map`?"
*(Answer: in the loop, request N+1 can't start until request N fully finishes; in
parallel we fire them all immediately, then wait once for the whole batch.)*

**Starting state:** skeleton + Segments 1–4 done (`branch: segment-4`).

**Ending state:**
```js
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

  const promises = ids.map((id) =>
    fetch(`${API}/posts/${id}`).then((response) => response.json())
  );

  const posts = await Promise.all(promises);

  console.timeEnd("parallel");
  show(posts.map((p) => `#${p.id}  ${p.title}`).join("\n"));
}
```

---

## Wrap-up *(~3 min)*

Recap as one sentence on the board:
**"`fetch` hands back a promise (a ticket for future data); `await` cashes the ticket
in; check `response.ok` because a bad status isn't an error; and fire requests in
parallel with `Promise.all` when they don't depend on each other."**

**If you have spare time / stretch ideas:**
- Chain two dependent requests: get a post, then `fetch` its author from `/users/{userId}`.
- Add a loading spinner / disable the button while awaiting.
- Ask: "How would you add a 5-second timeout to a fetch?" (teaser for `AbortController`).

---

## Branches (created by `setup.sh`)

| Branch | Contains | Use it to… |
|--------|----------|------------|
| `main` | All 5 segments complete | Your reference / final state |
| `start` | Skeleton only | Where the class begins |
| `segment-1` | Skeleton + Segment 1 | Catch up before Segment 2 |
| `segment-2` | + Segment 2 | Catch up before Segment 3 |
| `segment-3` | + Segment 3 | Catch up before Segment 4 |
| `segment-4` | + Segment 4 | Catch up before Segment 5 |

A student who falls behind runs e.g. `git checkout segment-3` and instantly has
everything through Segment 3, ready to follow Segment 4.
