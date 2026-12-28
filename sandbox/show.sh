# Runs inside the container (sandbox/ckb show). Asks the devnet node for the
# deployed contract and checks the code on chain against the deployment record.
set -euo pipefail

RPC=http://127.0.0.1:28114
RECORD=/work/hello-ckb/deployment/scripts.json

rpc() {
  curl -sf -m 5 -H 'content-type: application/json' \
    -d "{\"id\":1,\"jsonrpc\":\"2.0\",\"method\":\"$1\",\"params\":$2}" "$RPC"
}

rpc get_tip_block_number '[]' >/dev/null 2>&1 || offckb node --daemon >/dev/null

name=hello-world.bc
code_hash=$(jq -er ".devnet[\"$name\"].codeHash" "$RECORD") || { echo "No contract deployed yet."; exit 1; }
out_point=$(jq -c ".devnet[\"$name\"].cellDeps[0].cellDep.outPoint" "$RECORD")
tx=$(jq -r .txHash <<<"$out_point")
index=$(printf '0x%x' "$(jq -r .index <<<"$out_point")")

tip=$(rpc get_tip_block_number '[]' | jq -r .result)
tx_info=$(rpc get_transaction "[\"$tx\"]")
cell=$(rpc get_live_cell "[{\"tx_hash\":\"$tx\",\"index\":\"$index\"},true]")
chain_hash=$(jq -r '.result.cell.data.hash // "none"' <<<"$cell")

echo
echo "OffCKB $(offckb --version) devnet    tip block: $((tip))"
echo
echo "Contract:     $name"
echo "Deploy tx:    $tx"
echo "Tx status:    $(jq -r .result.tx_status.status <<<"$tx_info") in block $(($(jq -r '.result.tx_status.block_number // "0x0"' <<<"$tx_info")))"
echo "Cell status:  $(jq -r .result.status <<<"$cell")"
echo "Code hash:    $code_hash"
if [ "$chain_hash" = "$code_hash" ]; then
  echo "On chain:     code hash matches"
else
  echo "On chain:     MISMATCH ($chain_hash)"
  exit 1
fi
echo
