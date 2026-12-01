#!/usr/bin/env bash
# Writes the front page of UFish 26.10 Downloads (GitHub Pages) to stdout.
# Live ISO download links are populated client-side from the GitHub Releases
# API (tag: nightly) so new ISOs appear immediately after iso.yml publishes.
set -Eeuo pipefail

FINGERPRINT="A060 6FB8 ACBC 2561 D038  5E51 EBA6 07F8 BFC8 5FD3"
REPO="vitalo233-eng/ufish"
BASE_URL="https://vitalo233-eng.github.io/ufish"

cat << EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>UFish 26.10 Downloads</title>
<link rel="icon" href="favicon.svg" type="image/svg+xml">
<style>
  :root { color-scheme: light dark; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", Roboto, sans-serif;
    line-height: 1.6;
    margin: 0;
    padding: 2rem 1.25rem;
  }
  main { max-width: 46rem; margin: 0 auto; }
  h1 { margin: 0 0 0.5rem; font-size: 2rem; }
  h2 { margin: 2rem 0 0.75rem; font-size: 1.25rem; }
  .lead { opacity: 0.8; margin-top: 0; }
  .file {
    border: 1px solid color-mix(in srgb, currentColor 18%, transparent);
    border-radius: 0.75rem;
    padding: 0.9rem 1.1rem;
    margin: 0.75rem 0;
  }
  .file .name { font-weight: 600; word-break: break-all; }
  .file .meta { font-size: 0.875rem; opacity: 0.75; margin-top: 0.25rem; }
  pre {
    overflow-x: auto;
    padding: 0.9rem 1.1rem;
    border-radius: 0.65rem;
    background: color-mix(in srgb, currentColor 7%, transparent);
  }
  code { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 0.9rem; }
  a { color: #0b74de; text-decoration: none; }
  a:hover { text-decoration: underline; }
  footer { margin-top: 3rem; opacity: 0.7; font-size: 0.875rem; }
</style>
</head>
<body>
<main>
<h1>UFish 26.10 Downloads</h1>
<p class="lead">Live ISOs and APT repository for <strong>UFish 26.10</strong> — based on
Ubuntu 26.10 (Stonking Stingray) with Cutefish Desktop and native Firefox.</p>

<h2>UFish 26.10 Nightly ISO (amd64 &amp; arm64)</h2>
<p>Boot from USB to try UFish 26.10 and install it to disk. Images are published to
<a href="https://github.com/$REPO/releases/tag/nightly">GitHub Releases (nightly)</a>.</p>

<div id="isos">
  <div class="file">
    <div class="name"><a href="https://github.com/$REPO/releases/tag/nightly">Browse latest nightly ISOs on GitHub Releases</a></div>
    <div class="meta">Loading latest amd64 / arm64 build metadata…</div>
  </div>
</div>

<h2>APT repository for Ubuntu 26.10 (stonking)</h2>
<p>To install Cutefish Desktop on an existing Ubuntu 26.10 (<code>amd64</code> or <code>arm64</code>) system:</p>
<pre><code>sudo curl -fsSLo /etc/apt/keyrings/ufish.asc $BASE_URL/apt/ufish.asc
gpg --show-keys /etc/apt/keyrings/ufish.asc
echo "deb [signed-by=/etc/apt/keyrings/ufish.asc] $BASE_URL/apt stonking-nightly main" \\
  | sudo tee /etc/apt/sources.list.d/ufish.list
sudo apt update
sudo apt install cutefish-desktop</code></pre>

<h2>Signing key</h2>
<pre><code>UFish Archive &lt;ufish@users.noreply.github.com&gt;
ed25519, fingerprint $FINGERPRINT</code></pre>

<h2>Build transparency</h2>
<p><a href="apt/dists/stonking-nightly/commits">commits</a> lists the exact upstream commit of every
Cutefish component in the latest build, and
<a href="apt/dists/stonking-nightly/SHA256SUMS">SHA256SUMS</a> lists every package checksum.</p>

<footer>
Built and published by
<a href="https://github.com/$REPO/actions">GitHub Actions</a>
from <a href="https://github.com/$REPO">$REPO</a>.
Upstream desktop: <a href="https://github.com/cutefishos">cutefishos</a>.
</footer>
</main>
<script>
(async () => {
  const container = document.getElementById("isos");
  try {
    const res = await fetch("https://api.github.com/repos/$REPO/releases/tags/nightly");
    if (!res.ok) throw new Error("No nightly release yet");
    const rel = await res.json();
    const assets = rel.assets || [];
    const byName = Object.fromEntries(assets.map(a => [a.name, a]));
    const isos = assets.filter(a => a.name.endsWith(".iso")).sort((a, b) => a.name.localeCompare(b.name));
    if (!isos.length) throw new Error("No ISO assets yet");
    container.innerHTML = "";
    for (const iso of isos) {
      const base = iso.name.replace(/\.iso$/, "");
      const sha = byName[iso.name + ".sha256"];
      const pkgs = byName[base + ".packages"];
      const archMatch = base.match(/-(amd64|arm64)$/);
      const arch = archMatch ? archMatch[1] : "unknown";
      const gb = (iso.size / 1e9).toFixed(2) + " GB";
      const dt = new Date(iso.updated_at).toLocaleString("en-US", {
        year: "numeric", month: "long", day: "numeric",
        hour: "2-digit", minute: "2-digit", hourCycle: "h23"
      });
      const div = document.createElement("div");
      div.className = "file";
      div.innerHTML =
        '<div class="name"><a href="' + iso.browser_download_url + '">' + iso.name + '</a></div>' +
        '<div class="meta">' + arch + ' &middot; ' + gb + ' &middot; built ' + dt +
        (sha ? ' &middot; <a href="' + sha.browser_download_url + '">SHA-256</a>' : '') +
        (pkgs ? ' &middot; <a href="' + pkgs.browser_download_url + '">package list</a>' : '') +
        '</div>';
      container.appendChild(div);
    }
  } catch (e) {
    // Keep fallback link to GitHub Releases
  }
})();
</script>
</body>
</html>
EOF
