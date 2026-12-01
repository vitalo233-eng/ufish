# UFish 26.10

Distribution packaging, APT repository, and Live ISO builder for **UFish 26.10** — built on **Ubuntu 26.10 (Stonking Stingray)** with the upstream [Cutefish Desktop](https://github.com/cutefishos) (Wayland + C++/Skia) and native `.deb` **Firefox**.

## Highlights

- **Base OS:** Ubuntu 26.10 (`stonking`) with direct upstream Ubuntu & security updates (`stonking-updates`, `stonking-security`).
- **Desktop:** Upstream Cutefish Desktop components pulled and rebuilt nightly against Ubuntu 26.10 via GitHub Actions.
- **Browser:** Native `.deb` Firefox from Mozilla's official APT repository (with Cutefish global menu bar integration enabled, no Snap).
- **Architectures:** `amd64` (x64, BIOS + UEFI hybrid ISO) and `arm64` (UEFI ISO). *(32-bit `i386` is not supported by Ubuntu 26.10 or Cutefish).*
- **Hosting:** 100% on GitHub — APT repository on [GitHub Pages](https://vitalo233-eng.github.io/ufish/) and Live ISOs on [GitHub Releases](https://github.com/vitalo233-eng/ufish/releases).

## APT Repository (Ubuntu 26.10)

```shell
sudo curl -fsSLo /etc/apt/keyrings/ufish.asc https://vitalo233-eng.github.io/ufish/apt/ufish.asc
gpg --show-keys /etc/apt/keyrings/ufish.asc
echo "deb [signed-by=/etc/apt/keyrings/ufish.asc] https://vitalo233-eng.github.io/ufish/apt stonking-nightly main" \
  | sudo tee /etc/apt/sources.list.d/ufish.list
sudo apt update
sudo apt install cutefish-desktop
```

## Building locally

Build packages inside Ubuntu 26.10:

```shell
sudo apt install devscripts equivs --no-install-recommends
debian/build.sh --install
```

Build the Live ISO (inside a Debian/live-build environment with `ubuntu-archive-keyring` and `stonking` debootstrap script):

```shell
sudo iso/build.sh
```

## License

Based on `cutefishos/packaging`. Each component's license and copyright notice is preserved in its `debian/copyright`.
