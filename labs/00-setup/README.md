# Lab 00 — Setup

## Objective

Install everything the later labs need, and prove each piece works before you
depend on it.

## What you will learn

- What the Deploy on Friday toolchain is and why each piece is there
- How to install Docker, Python, Git, and the GitHub CLI
- How to verify an install instead of assuming it worked

## Prerequisites

- A Linux machine (or Windows with WSL2) with internet access
- A user account that can use `sudo`
- A free GitHub account
- About 30 minutes

## Steps

### 1. Install Docker

Docker builds and runs the app containers. Follow the official Docker
install for your distribution, or use Docker's convenience script on Ubuntu
and Debian:

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker
```

Verify it:

```bash
docker run --rm hello-world
```

You should see `Hello from Docker!`. If you see a permission error, log out
and back in so the group change takes effect, then try again.

### 2. Install Python 3.11 or later

Most distributions already have it:

```bash
python3 --version
```

You need 3.11 or later. If yours is older, install a newer Python from your
distribution's packages or from [python.org](https://www.python.org/downloads/).

### 3. Install Git

```bash
git --version
```

Install it from your distribution's packages if it is missing
(`sudo apt install git` on Ubuntu/Debian).

### 4. Install the GitHub CLI

The GitHub CLI (`gh`) is how you check your GitHub login from the terminal,
and it is how later labs find your username. Install it from
[cli.github.com](https://cli.github.com/) — on Ubuntu/Debian:

```bash
sudo apt install gh
```

Then log in:

```bash
gh auth login
```

Choose GitHub.com, HTTPS, and your usual login method. Verify it:

```bash
gh auth status
```

You should see your username and `Logged in to github.com`.

### 5. Fork this repository

Open <https://github.com/NetworkNerd1337/Deploy-on-Friday> and click **Fork**.
Forking gives you your own copy, so you can push branches and open pull
requests against your own repository without touching anyone else's. The
later labs run GitHub Actions on your fork — nothing runs on the upstream
repository.

### 6. Clone your fork and install the Python packages

```bash
git clone https://github.com/YOUR-USERNAME/Deploy-on-Friday.git
```

Use your own GitHub username in place of `YOUR-USERNAME`. Then:

```bash
cd Deploy-on-Friday
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Keep the virtual environment activated whenever you run a lab script. If your
shell prompt does not show `(.venv)`, run `source .venv/bin/activate` again.

### 7. Run the environment check

```bash
bash labs/00-setup/check-env.sh
```

## Expected output

The check script prints one line per item, then a summary. On a ready machine
it looks like this:

```text
[PASS] git is installed (git version 2.43.0)
[PASS] docker is installed (Docker version 28.x)
[PASS] docker daemon is running
[PASS] python3 is 3.12 (need 3.11+)
[PASS] pip is available
[PASS] curl is installed
[PASS] flask is importable
[PASS] pytest is importable
[PASS] gh is authenticated as YOUR-USERNAME
[PASS] this clone is a Deploy-on-Friday repository

10 passed, 0 failed.
Your machine is ready for Lab 01.
```

The exact versions and your username will differ. What matters is that every
line says PASS. A FAIL line tells you what to fix and usually how.

## Check your work

- [ ] `docker run --rm hello-world` prints `Hello from Docker!`
- [ ] `python3 --version` prints 3.11 or later
- [ ] `gh auth status` shows you logged in to github.com
- [ ] You forked the repository and cloned your fork, not the upstream
- [ ] `bash labs/00-setup/check-env.sh` ends with `0 failed`
