# Run a MindChain validator

A validator helps keep the chain honest and earns NILA for it. You do two things:

1. **On the validator platform** (website): stake 100,000 NILA with your wallet. You also leave and withdraw there, and see your status and rewards there.
2. **On your server** (this folder): run the validator programs with the **same wallet**. They post a claim
   every 6 hours and check the claims of others.

Platform: https://testnet-validator.mwscan.io

**Time needed:** about 30 minutes to set up, then the first sync runs by itself. It takes about 3 to 4 hours for every day the chain has existed (measured with a normal provider; a faster Sepolia plan helps). Your validator posts its first claim only after the sync is finished.

Just want to read the chain? Use the [node](../node) instead. It needs no money and no key.

## Words you will see

| Word | Meaning |
|---|---|
| **Stake** | NILA you lock to become a validator. The minimum is 100,000. |
| **Claim** | Every 6 hours your validator posts a claim about the chain. If nobody proves it wrong, you earn a reward. |
| **Bond** | A small amount of Sepolia ETH (0.008) locked with each claim. You get it back when the claim is settled, about 10 days later. |

## Before you start

1. **A Linux server:** 8 CPU cores, 32 GB memory, 200 GB fast disk. It must be a 64-bit Intel/AMD machine (x86_64). Tested on Ubuntu 22.04; other common Linux systems (Debian, Fedora and similar) should work too. Windows and Mac computers, and ARM servers (including Apple chips), are not supported.
2. **Docker.** Check with `docker --version`. If it is missing, run:
   ```
   curl -fsSL https://get.docker.com | sh
   sudo usermod -aG docker $USER
   ```
   Then log out and log in again.
3. **Two links (URLs) from a Sepolia provider.** Your validator reads Ethereum's Sepolia test network, and a
   provider gives you the links for it. Alchemy, Infura and QuickNode have plans: create an account, make a
   **Sepolia** project, and copy:
   - the **RPC URL**: a link starting with `https://`
   - the **Beacon API URL**: another link starting with `https://`
   These are links, not wallet addresses.
   **Important:** your RPC plan must include the **debug API**. Without it your validator cannot defend
   itself. `./check.sh` tells you if it is missing.
4. **A new wallet** used only for this validator (make one in MetaMask). Keep its private key safe.
5. **100,000 NILA plus a little extra for fees** in that wallet, on the MindChain. The faucet gives only
   20 NILA, so ask the MindChain team for test NILA.
6. **About 0.05 Sepolia ETH** in the same wallet (claim bonds and fees). Free from any Sepolia faucet.

## Set it up

**1. Stake on the platform.** Open https://testnet-validator.mwscan.io, connect your wallet, and stake
100,000 NILA. Your status must show *Active*.

**2. Get the files and open this folder.** (Repo: https://github.com/mwchain/testnet-setup-kit)
```
git clone https://github.com/mwchain/testnet-setup-kit.git
cd testnet-setup-kit/validator
```

**3. Put your two Sepolia links in `validator.env`.**
```
nano validator.env
```
Replace `https://YOUR-SEPOLIA-RPC-URL` with your RPC URL link and `https://YOUR-SEPOLIA-BEACON-URL` with your Beacon URL link. Save with `Ctrl+O`, `Enter`,
then `Ctrl+X`. Change nothing else.

**4. Put your wallet key in a private file.** It must be the **same wallet** you staked with.
```
cp validator.key.env.example validator.key.env
chmod 600 validator.key.env
nano validator.key.env
```
Replace `0xYOUR-VALIDATOR-PRIVATE-KEY` with your wallet's private key. **Never share this file, never
upload it, never paste it in a chat, never type it on the website.**

**5. Start.**
```
./start.sh
```
This one command does everything: it downloads the validator programs (a few hundred MB) from the GitHub
release of this repo, checks that they are unchanged, builds your validator on this machine, tests your
setup, and starts only if every check says `OK`. It needs a few minutes the first time.

If a line says `FAIL`, it tells you what to fix. Fix it and run `./start.sh` again.

**6. Watch it sync.**
```
./status.sh
```
`WAIT: still syncing` is normal for the first hours. When it says `OK: in sync with Ethereum`, your
validator is working. It posts its first claim by itself after that. Your stake, rewards and penalties
are on the platform.

## Daily commands

| I want to... | Command |
|---|---|
| See if it works | `./status.sh` |
| Check my settings again | `./check.sh` |
| Stop it | `docker compose down` |
| Start it again | `./start.sh` |
| Update to the newest version | `git pull && ./start.sh` |

Stake, rewards, penalties, leaving and withdrawing are all on the platform.

## How you earn and lose

- A claim that is at least 7 days old and was not proven wrong earns **100 NILA**. At most one claim per
  6 hours is paid.
- If you prove someone else's claim wrong, you receive 40% of the stake they lose.
- A wrong claim of yours costs 5% of your stake and its bond. A lost move or running out of time costs 1%.
- A penalty waits 2 days before it is taken, and the team can cancel a wrong one in that time.

**Keep your server running.** If someone challenges a correct claim and your server is off, you lose by
timeout.

## Leaving safely

Do not just switch the server off while you have open claims.

1. On the server: `docker compose stop mc-proposer`. No new claims. Leave everything else running.
2. On the platform: press **Leave**. Rewards for new claims stop.
3. Keep the rest running for about 10 days, until your open claims are settled.
4. On the platform: **Withdraw** when it is available. Your stake is locked for 1 day, and also until all
   games up to that time are judged (a week or more).

## Backup

Back up **one thing: your wallet** (its seed phrase or private key). Keep the copy offline (paper or a
password manager), never only on the server. **If you lose the wallet, your stake is lost: nobody can
recover it.**

You do not need to back up anything else. `validator.env` is just your two Sepolia links, and the chain
data downloads again by itself (the first sync, see above). Never back up `validator.key.env` into this
repo, a chat or a shared drive.

## Move to another server

The rule: **never run two validators with the same wallet at the same time.** They would fight over the
same wallet: duplicate claims (each locks a bond) and failed transactions.

1. **New server:** follow "Set it up" steps 2 to 4, but start with `./start.sh --sync-only`. This runs only
   the node, so nothing touches your wallet yet. Wait until `./status.sh` says `OK: in sync with Ethereum`.
2. **Old server:** `docker compose stop mc-proposer mc-challenger`.
3. **New server:** `./start.sh`. It runs the checks and starts the proposer and challenger.
4. **Old server:** when the new one works, `docker compose down -v` and delete `validator.key.env`.

The gap between steps 2 and 3 is only a few minutes. A short pause is safe: a dispute gives each side 3.5
days to answer. Do not leave both servers off for longer than a few hours.

If your server dies, do the same on a new server from your wallet backup, as fast as you can.

## Pause or reboot

- After a reboot the programs start again by themselves. If you stopped them yourself
  (`docker compose stop` or `down`), start them with `./start.sh`.
- Keep the clock of the server correct (most servers do this automatically).
- Short downtime (minutes to a few hours) is fine. Long downtime means missed claims and, if someone
  challenges one of your claims, a lost game.

## Stop for good

1. Follow "Leaving safely" until the stake is withdrawn.
2. `docker compose down -v` stops the programs and **deletes the chain data**. (Without `-v` the data stays,
   so you can start again later.)
3. Delete `validator.key.env`, move any NILA or Sepolia ETH left in the wallet, and cancel your Sepolia plan.

## If the team starts a new testnet

A new testnet means a new chain: the old data is useless. Run `docker compose down -v`, then `git pull`,
then `./start.sh`. The team will announce this.

## Good to know

- **Your wallet key lives on your server.** Anyone who steals it can act as your validator. Use a wallet
  only for this, and keep little else in it.
- **It is not an archive node.** It keeps the last 500,000 blocks (about 11 days) of history. Do not
  shorten this: your challenger needs it.
- **No port needs to be open.** Your server connects out by itself.
- Your private key goes only to the proposer and challenger programs on your server.
- Stopping with `docker compose down` keeps your data.

## Something is wrong

| What you see | What to do |
|---|---|
| `FAIL ... no debug API` | Your Sepolia plan has no debug API. Use a plan that includes it. |
| `FAIL ... not an active validator` | Stake on the platform first, with the same wallet as in `validator.key.env`. |
| `FAIL ... no NILA left for fees` | Send a little more NILA to your wallet. |
| `FAIL ... Sepolia ETH` | Send more Sepolia ETH to your wallet. |
| `Create validator.key.env first` | Do step 4. |
| `still has YOUR-... placeholders` | Do step 3 and step 4. |
| The server was rebooted | The programs restart by themselves. If not: `./start.sh`. |
| The disk is full | Everything stops. Free space or use a bigger disk, then `./start.sh`. |
| Your Sepolia plan ran out of requests | The node falls behind. Upgrade the plan or change the links in `validator.env`, then `docker compose up -d --force-recreate`. |
| `genesis hash in the storage does not match` in `docker compose logs mc-reth` | This server still has data from an older chain. Run `docker compose down -v`, then `./start.sh`. |
| `permission denied` for docker | Run the `usermod` command in "Before you start", then log out and in. |
