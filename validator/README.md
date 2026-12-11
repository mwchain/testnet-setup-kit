# Run a NILA validator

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
5. **100,000 NILA plus a little extra for fees** in that wallet, on the NILA chain. The faucet gives only
   20 NILA, so ask the NILA team for test NILA.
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

**5. Download the programs and check everything.**
```
./install.sh
./check.sh
```
`./install.sh` downloads the validator programs (a few hundred MB) from the GitHub release of this repo,
checks that they are unchanged, and builds your validator. Then `./check.sh` tests your setup.
Every line must start with `OK`. A `FAIL` line says what to fix. Run it again after fixing.

**6. Start.**
```
docker compose up -d
```

**7. Watch it sync.**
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
| Start it again | `docker compose up -d` |
| Update to the newest version | `git pull && ./install.sh && docker compose up -d` |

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
| `permission denied` for docker | Run the `usermod` command in "Before you start", then log out and in. |
