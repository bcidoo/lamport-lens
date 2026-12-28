# Lamport Lens

Open index.html locally. Choose any sample, change the account, then inspect the fee and change in SOL. The sample identifiers are fictional. For a custom receipt, expand the JSON panel, paste only public transaction JSON, and choose Read JSON. Never enter wallet credentials.

Run with Node 24, without installing packages:

    node check.test.js
    node receipt.test.js
    node build.js
    node build.js new-demo.html

The last command creates a new file. The build tests use a small DOM substitute. They do not test browser layout.

## API
Load receipt.js and call readReceipt(json, accountIndex). Input can be a result or the full RPC response. Return values use BigInt lamports. Account 0 pays the transaction fee. Net change is post minus pre. Other change is net change plus this account's fee. Other change can include rent and multiple flows. A zero net change can hide offsetting transfers. Token balances are excluded. Unsafe numeric inputs are rejected. No authenticity checks, signing, storage, or network access.

Load check.js and call checkTask({deposit,fee,signature,secret,verified}) with booleans or null. The result is an advisory checklist based on self-reported answers. It cannot verify a site.

Reference: https://solana.com/docs/rpc/json-structures

Built with AI assistance. Includes only synthetic samples. No wallet or RPC service is required.
