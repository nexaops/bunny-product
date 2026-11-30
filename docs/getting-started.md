# Activate Bunny and run a plan

[Download and extract the package for your computer](../distribution/README.md).
[Request a customer key and activate Bunny](../distribution/ACTIVATION.md).
Each package includes an offline USER-GUIDE.html. Internet access is required to activate the key and authorize each solve.

## macOS and Linux

Open a terminal in the extracted package folder.

On macOS, clear the download quarantine flag first. macOS blocks programs
downloaded through a browser unless they are signed with an Apple Developer
certificate, and Bunny is not signed. Without this, the first command below is
stopped with no explanation: either a dialog saying Apple could not verify the
program, or a silent `Killed: 9` in the terminal. This is harmless on Linux and
when the flag is absent.

```bash
xattr -c ./bunny
```

Then run:

```bash
./bunny --help
./bunny set key
./bunny license status
./bunny -i samples/normal.json -o plan.json --quality 10 --limit 1s -t 2
```

Paste the key at the hidden prompt. The program stores it in your OS credential
store. The command `license status` checks online access and remaining allowance
without using a solve. Keep the key out of input JSON, shell arguments and GitHub.

On Windows PowerShell use `.\bunny.exe` in place of `./bunny`. Check with Nexa Ops
for your platform’s pilot availability before buying. Interactive Linux
activation requires a running, unlocked Secret Service provider. Ask about
headless setup if you’re deploying on a server.

Inspect the CLI summary for assigned work, routes and cost. Open `plan.json`
to inspect stops and unassigned work. A plan can be feasible with unassigned
orders. If a stop is urgent, set its priority and review the result before dispatch.

## Connect a local application

Start Bunny from the same OS account that saved the key:

```bash
./bunny --serve 127.0.0.1:8080
```

From another terminal in the package directory:

```bash
curl -fsS http://127.0.0.1:8080/solve \
  -H 'Content-Type: application/json' \
  --data-binary @samples/normal.json \
  -o plan.json
```

The local listener shares the server account’s license and quota. Keep it on
loopback unless your integration adds its own access controls. Each API solve
authorizes online. Quota counts admitted attempts, including failed or
interrupted ones. Access terms and allowed workload sizes are agreed in the
trial or commercial offer.

## Travel data and privacy

The bundled sample already contains a travel matrix. You can supply your own
matrix or send geographic coordinates to a configured routing service such as
your own OSRM instance. That provider receives the locations needed to compute
travel. The Bunny licensing service receives aggregate input counts, search
settings and run summaries. Raw orders, locations, matrices and route plans
are not sent to the licensing service. Do not post a key or customer data to
public GitHub issues.
