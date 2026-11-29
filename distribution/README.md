# Download Bunny

Bunny is proprietary software, licensed for evaluation. Read the
[evaluation licence](../LICENSE) before you download: installing or running
Bunny means you accept it.

Downloads are published as **[GitHub Releases](https://github.com/nexaops/bunny-product/releases/latest)**.
You can download before requesting access. Running a plan requires a customer
key and an internet connection.

| Computer | Package |
|---|---|
| Mac with Apple silicon (M-series) | [Download for Apple silicon](https://github.com/nexaops/bunny-product/releases/latest/download/bunny-darwin-arm64.zip) |
| Mac with an Intel processor | [Download for Intel Mac](https://github.com/nexaops/bunny-product/releases/latest/download/bunny-darwin-amd64.zip) |
| Linux with a 64-bit Intel or AMD processor | [Download for Linux](https://github.com/nexaops/bunny-product/releases/latest/download/bunny-linux-amd64.zip) |
| Windows with a 64-bit Intel or AMD processor | [Download for Windows](https://github.com/nexaops/bunny-product/releases/latest/download/bunny-windows-amd64.zip) |

On a Mac, **Apple menu → About This Mac** shows your chip or processor. Apple silicon has been tested locally. Confirm pilot support with Nexa Ops for the other builds. Interactive activation on Linux needs an unlocked Secret Service credential store.

**Start here after downloading** — [Get your key, activate Bunny and run a sample](ACTIVATION.md). The same file is inside every ZIP, alongside the offline user guide and example orders.

## Verify your download

Each release publishes [`SHA256SUMS`](https://github.com/nexaops/bunny-product/releases/latest/download/SHA256SUMS)
alongside the packages. Compare the checksum of the file you downloaded
against the entry for your platform.

```sh
shasum -a 256 bunny-darwin-arm64.zip
```

Every package also carries its own `SHA256SUMS` covering the files inside it,
and a `build-info.json` recording the toolchain and the licence service the
build is pinned to.
