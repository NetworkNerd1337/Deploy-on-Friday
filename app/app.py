"""Friday App — the demo application Deploy on Friday delivers.

Two routes:
  /        a page showing the app version and the build it came from
  /health  JSON with status, version, and build — what load balancers,
           health gates, and smoke tests check

The version is how a deploy becomes visible: when the version on the
homepage changes, new code is live. It comes from the APP_VERSION
environment variable and defaults to "1.0.0". The build identifier comes
from GIT_SHA and defaults to "dev" when the app runs outside a container.

FORCE_UNHEALTHY=1 makes /health answer 503. It exists for one reason: the
Lab 05 rollback drill, where a bad deploy must fail its health check so
the gate refuses it. Never set it in a real deploy.
"""

import os

from flask import Flask, jsonify, render_template

app = Flask(__name__)


def _version():
    return os.environ.get("APP_VERSION", "1.0.0")


def _sha():
    return os.environ.get("GIT_SHA", "dev")


@app.route("/")
def index():
    return render_template("index.html", version=_version(), sha=_sha())


@app.route("/health")
def health():
    if os.environ.get("FORCE_UNHEALTHY") == "1":
        return jsonify({"status": "unhealthy", "version": _version(), "sha": _sha()}), 503
    return jsonify({"status": "ok", "version": _version(), "sha": _sha()})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
