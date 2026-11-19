// The first piece of your off chain library: one place that builds clients,
// so every script talks to the same networks the same way.
import { createPublicClient, http, type Chain } from "viem";
import { anvil, sepolia } from "viem/chains";

export function publicClient(chain: Chain = anvil, url?: string) {
  return createPublicClient({ chain, transport: http(url) });
}

export const testnet = () => publicClient(sepolia, process.env.TESTNET_RPC_URL);
