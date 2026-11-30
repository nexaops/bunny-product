# Get your key and run your first plan

1. Visit [Nexa Ops](https://nexaops.io/#contact) and request a Bunny evaluation or commercial key. Include your operating system, approximate daily delivery volume and what you want to plan. Nexa Ops agrees the allowance with you and sends your customer key privately.
2. Extract the ZIP. Open Terminal or PowerShell in the folder containing the Bunny executable and the samples folder.
3. Run the commands below one at a time. At the first prompt, paste your customer key and press Enter. The key stays hidden while you type. Bunny saves it in your operating system’s credential store.
4. Check the status output for active access and remaining allowance. The final command plans the bundled orders and writes the result to plan.json in the current folder.

### macOS or Linux

On macOS, clear the download quarantine flag first. macOS blocks programs downloaded through a browser unless they are signed with an Apple Developer certificate, and Bunny is not signed. Without this, the next command is stopped with no explanation: either a dialog saying Apple could not verify the program, or a silent `Killed: 9` in the terminal. This command is harmless on Linux and when the flag is absent.

```sh
xattr -c ./bunny
```

Then run:

```sh
./bunny set key
./bunny license status
./bunny -i samples/normal.json -o plan.json --quality 10 --limit 1s -t 2
```

### Windows PowerShell

```powershell
.\bunny.exe set key
.\bunny.exe license status
.\bunny.exe -i samples/normal.json -o plan.json --quality 10 --limit 1s -t 2
```

Open plan.json to see which driver serves each stop and which orders need attention. Open USER-GUIDE.html in the extracted folder for the full offline walkthrough.

Bunny checks access online before each solve. Checking status uses no allowance. An authorized solve counts even if interrupted. If access is inactive or the allowance is exhausted, contact Nexa Ops privately. Keep the key out of shared files and public issues.
