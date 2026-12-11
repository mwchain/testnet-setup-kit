# Run a MindChain node

This gives you your own copy of the MindChain test chain and your own RPC address. You need no wallet, no
money and no key. Your node checks every block itself, so you do not have to trust anyone.

**Time needed:** about 15 minutes to set up. The first sync then runs by itself. How long it takes depends on how old the chain is: about 3 to 4 hours for every day the chain has existed (measured with a normal provider; a faster Sepolia plan helps). Until the sync is finished your node is behind the chain, so do not use it yet.

## Before you start

1. **A Linux server** (a rented cloud server is fine): 4 CPU cores, 16 GB memory, 100 GB fast disk. It must be a 64-bit Intel/AMD machine (x86_64). Tested on Ubuntu 22.04; other common Linux systems (Debian, Fedora and similar) should work too. Windows and Mac computers, and ARM servers (including Apple chips), are not supported.
2. **Docker.** Check with `docker --version`. If it is missing, run:
   ```
   curl -fsSL https://get.docker.com | sh
   sudo usermod -aG docker $USER
   ```
   Then log out and log in again.
3. **Two links (URLs) from a Sepolia provider.** Your node reads Ethereum's Sepolia test network, and a
   provider gives you the links for it. Alchemy, Infura and QuickNode have free plans: create an account,
   make a **Sepolia** project, and copy:
   - the **RPC URL**: a link starting with `https://`
   - the **Beacon API URL**: another link starting with `https://` (many providers show it in the same account)
   These are links, not wallet addresses.

## Set it up

**1. Get the files and open this folder.** (Repo: https://github.com/mwchain/testnet-setup-kit)
```
git clone https://github.com/mwchain/testnet-setup-kit.git
cd testnet-setup-kit/node
```

**2. Put your two links in `node.env`.**
```
nano node.env
```
Replace `https://YOUR-SEPOLIA-RPC-URL` with your RPC URL link, and `https://YOUR-SEPOLIA-BEACON-URL` with your
Beacon URL link. Save: press `Ctrl+O`, `Enter`, then `Ctrl+X`. Change nothing else.

**3. Start.**
```
./start.sh
```
This one command does everything: it downloads the node programs (about 180 MB) from the GitHub release of
this repo, checks that they are unchanged, builds your node on this machine, and starts it. It needs a few
minutes the first time.

**4. Check on it.**
```
./status.sh
```
At first you will see `WAIT: still syncing`. That is normal: the node is reading the whole chain from
Ethereum. Come back later and run `./status.sh` again. When it says **`OK: in sync with Ethereum`**,
you are done.

## Use your node

Your RPC address is `http://127.0.0.1:8545`. To add it to MetaMask:

| Field | Value |
|---|---|
| Network name | MindChain Testnet (my node) |
| RPC URL | http://127.0.0.1:8545 |
| Chain ID | 2727 |
| Currency symbol | NILA |

To let other computers use your node, open `.env`, change `RPC_BIND=127.0.0.1` to `RPC_BIND=0.0.0.0`,
open port 8545 in your firewall, and put a rate limiter in front of it.

## Daily commands

| I want to... | Command |
|---|---|
| See if it works | `./status.sh` |
| See the log | `docker compose logs --tail 50` |
| Stop it | `docker compose down` |
| Start it again | `./start.sh` |
| Update to the newest version | `git pull && ./start.sh` |

Your data is kept when you stop it.

## Backup, moving and stopping

- **Backup:** there is nothing to back up. A node has no wallet and no key. If the server is lost, set up a
  new one with the steps above and let it sync again.
- **Move to another server:** just do the steps above on the new server. Then stop the old one.
- **Stop:** `docker compose down` keeps the chain data, so you can start again later with `./start.sh`.
  `docker compose down -v` also **deletes the chain data** (use it when you are finished for good).
- **After a reboot** the node starts again by itself. If you stopped it yourself, run `./start.sh`.
- **If the team starts a new testnet,** the old data is useless: `docker compose down -v`, `git pull`,
  `./start.sh`. The team will announce this.

## Good to know

- **It is not an archive node.** It keeps only the most recent state (about the last 5 hours), so the
  disk stays small. Balances, transactions and contract calls work. Questions about the state of an old
  block do not. For old data use the public RPC or the explorer.
- **No port needs to be open.** Your node connects out to the network by itself.
- New blocks arrive within seconds. They are confirmed once they appear on Ethereum, about 1 hour later.

## Something is wrong

| What you see | What to do |
|---|---|
| `still has the placeholder value` | You did not finish step 2. Edit `node.env` again. |
| `WAIT: still syncing` for many hours | Check your Sepolia provider plan limits. Run `docker compose logs --tail 50 mc-node`. |
| `The node does not answer yet` | Wait 5 minutes after starting. Still nothing: `docker compose logs --tail 50`. |
| The disk is full | The node stops. Free space or use a bigger disk, then `./start.sh`. |
| Your Sepolia plan ran out of requests | The node falls behind. Upgrade the plan or change the links in `node.env`, then `docker compose up -d --force-recreate`. |
| `genesis hash in the storage does not match` in `docker compose logs mc-reth` | This server still has data from an older chain. Run `docker compose down -v`, then `./start.sh`. |
| `permission denied` for docker | Run the `usermod` command from "Before you start", then log out and in. |
