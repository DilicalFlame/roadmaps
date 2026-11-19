import { publicClient } from "hunter/chain";

const client = publicClient();
console.log("block", await client.getBlockNumber());
