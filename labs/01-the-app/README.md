# Lab 01 — The App

## Objective

Run the demo app on your own machine, read its code until you understand
every line, make your first change, and prove the change with a test.

## What you will learn

- What the Friday App is and what its two endpoints do
- How the version string is the thing a deploy changes
- How to run a Flask app and its tests locally

## Prerequisites

- Lab 00 done: toolchain installed and verified
- The repository cloned, virtual environment activated

## The app

The app lives in `app/`. It is deliberately small — the whole thing is one
file you can read in a minute:

- `app/app.py` — the Flask application
- `app/templates/index.html` — the homepage
- `app/tests/test_app.py` — the tests
- `app/Dockerfile` — how the app is packed into an image (Lab 03 uses it)

It has two endpoints:

| Endpoint | What it returns |
| --- | --- |
| `/` | A page showing the app version and the build it came from |
| `/health` | JSON: `{"status": "ok", "version": "...", "sha": "..."}` |

The version is the point of the whole lab series. When a deploy lands, the
version on the homepage changes — that is how you *see* a deploy. The
version comes from the `APP_VERSION` environment variable and defaults to
`1.0.0`. The build identifier comes from `GIT_SHA` and defaults to `dev`
when the app runs outside a container. Later labs set both from the
pipeline, so the page always shows exactly which code is live.

`/health` is what machines check. Load balancers, health gates, and smoke
tests all call it and look for `"status": "ok"`. If the app is broken, it
answers 503 instead — Lab 05 uses that on purpose.

## Steps

### 1. Read the code

Open `app/app.py` and read it top to bottom. It is about 40 lines. Before
you run anything, make sure you can answer:

- Where does the version come from, and what is it when no environment
  variable is set?
- What does `/health` return, and when does it return 503?
- What does `if __name__ == "__main__":` do?

Then read `app/tests/test_app.py`. Each test starts the app in memory
(Flask's test client — no server needed) and checks one behavior. Notice
the test that sets `FORCE_UNHEALTHY=1` and expects a 503: the tests cover
the failure path, not just the happy path.

### 2. Run the app

From the repository root, with the virtual environment activated:

```bash
python app/app.py
```

Open <http://127.0.0.1:5000/> in a browser. You should see "Friday App",
version `1.0.0`, build `dev`. Then check the health endpoint:

```bash
curl http://127.0.0.1:5000/health
```

Expected output:

```json
{"sha": "dev", "status": "ok", "version": "1.0.0"}
```

Stop the server with Ctrl-C when you are done looking.

### 3. Run the app with a version

The version is an environment variable, so set it and run again:

```bash
APP_VERSION=1.0.0 GIT_SHA=local-test python app/app.py
```

The homepage now says build `local-test`. This is the same mechanism the
Docker image and the pipeline use later — the app itself never changes, the
environment around it does.

### 4. Run the tests

```bash
python3 -m pytest app/tests -v
```

Expected output: 5 tests, all passing.

```text
app/tests/test_app.py::test_home_returns_200_and_shows_version PASSED
app/tests/test_app.py::test_health_returns_ok_json PASSED
app/tests/test_app.py::test_health_defaults_when_no_env_set PASSED
app/tests/test_app.py::test_health_returns_503_when_forced_unhealthy PASSED
app/tests/test_app.py::test_unknown_route_returns_404 PASSED

5 passed
```

### 5. Make your first change

Change the tagline on the homepage. In `app/templates/index.html`, change
this line:

```html
<p>A small app, delivered by a pipeline.</p>
```

to something of your own — for example:

```html
<p>A small app, delivered by a pipeline — and I changed this line.</p>
```

Then bump the version. In `app/app.py`, change the default:

```python
def _version():
    return os.environ.get("APP_VERSION", "1.0.0")
```

to:

```python
def _version():
    return os.environ.get("APP_VERSION", "1.0.1")
```

Run the app again and check the homepage: it should show your line and
version `1.0.1`. That version bump is a deploy in miniature — you changed
the code, and the visible version moved with it. Every later lab is a
bigger, safer version of exactly this.

### 6. Prove it with the tests

Run the tests again:

```bash
python3 -m pytest app/tests -v
```

They should still pass — 5 passed. The tests do not check the tagline, so
your change does not break them; they do check that the version flows from
the environment into the page and the health endpoint, so a mistake in
`app.py` would show up here before it ever reached a server.

### 7. Commit your change

```bash
git add app/
git commit -m "Lab 01: my first change and version 1.0.1"
git push
```

Pushing to your fork is safe — nothing deploys yet. There is no pipeline
until Lab 02.

## Expected output

- `http://127.0.0.1:5000/` shows the homepage with your tagline and version
  `1.0.1`
- `curl http://127.0.0.1:5000/health` returns
  `{"status": "ok", "version": "1.0.1", "sha": "dev"}`
- `python3 -m pytest app/tests -v` shows 5 passed
- Your change is committed and pushed to your fork

## Check your work

- [ ] You can explain where the version comes from and what `/health` is for
- [ ] The homepage shows your tagline and version `1.0.1`
- [ ] All 5 tests pass after your change
- [ ] The change is committed and pushed to your fork
