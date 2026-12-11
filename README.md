# MindChain community kits

Run a node or a validator of the MindChain test network (chain 2727) on your own Linux server. Every step is a command to copy and paste.

## Which one do I want?

| I want to... | Use | You need |
|---|---|---|
| Have my own copy of the chain and my own RPC address (for my app, bot or indexer) | **[node](node)** | A server and a free Sepolia account. No wallet, no money. |
| Help secure the chain and earn NILA | **[validator](validator)** | Everything the node needs, plus 100,000 test NILA and some Sepolia ETH. You stake on the [validator platform](https://testnet-validator.mwscan.io). |

Not sure? Start with the **node**. It is free, safe, and you can become a validator later.

## Get the kit

```
git clone https://github.com/mwchain/testnet-setup-kit.git
cd testnet-setup-kit
```
Then open the folder you want (`node` or `validator`) and follow the README inside it.

## Words you will see

| Word | Meaning |
|---|---|
| **NILA** | The coin of this chain. It pays for transactions. |
| **Node** | A program that keeps a copy of the chain and checks every block. |
| **RPC URL** | A web link (`https://...`) that apps use to talk to a node. It is a link, not a wallet address. |
| **Sepolia** | Ethereum's test network. MindChain saves its data there. |
| **Validator** | A node with a stake that watches the chain and earns NILA for honest work. |
| **Docker** | A free tool that runs the programs for you, so you install nothing else. |

## The network

| | |
|---|---|
| Chain ID | 2727 |
| Currency | NILA |
| Public RPC | https://testnet-rpc.mwchain.io |
| Explorer | https://testnet.mwscan.io |
| Faucet (20 NILA) | https://testnet.mwscan.io/faucet |
| Saves its data on | Ethereum Sepolia |

## What is in this folder

- `node/` the node kit.
- `validator/` the validator kit.
- `chain/` the chain files both kits read. Do not edit them.
- `image/` the Docker recipe and the download script the two kits use. You can ignore it.

No private keys are stored here. Your own `validator.key.env` file is ignored by git: never commit it.
