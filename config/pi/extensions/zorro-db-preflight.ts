// Preflight DBHub calls to Zorro production so an unreachable private RDS
// endpoint fails in seconds with a network hint instead of DBHub's timeout.

import net from "node:net";

const ZORRO_DB_HOST =
  "zorro-production-cluster.cluster-cabvaipopn5b.eu-west-1.rds.amazonaws.com";
const ZORRO_DB_PORT = 3306;
const CONNECT_TIMEOUT_MS = 2000;

function isDbhubCall(event: any): boolean {
  const tool = typeof event?.input?.tool === "string" ? event.input.tool : "";
  if (event?.toolName === "mcp") return tool.startsWith("dbhub_");
  return (
    typeof event?.toolName === "string" && event.toolName.startsWith("dbhub_")
  );
}

function canReachDatabase(timeoutMs: number): Promise<boolean> {
  return new Promise((resolve) => {
    const socket = net.createConnection({
      host: ZORRO_DB_HOST,
      port: ZORRO_DB_PORT
    });
    let settled = false;
    const finish = (ok: boolean) => {
      if (settled) return;
      settled = true;
      socket.destroy();
      resolve(ok);
    };
    socket.setTimeout(timeoutMs, () => finish(false));
    socket.once("connect", () => finish(true));
    socket.once("error", () => finish(false));
  });
}

export default function (pi: any) {
  pi.on("tool_call", async (event: any) => {
    if (!isDbhubCall(event)) return;
    if (await canReachDatabase(CONNECT_TIMEOUT_MS)) return;

    return {
      block: true,
      reason:
        `Zorro prod DB is unreachable at ${ZORRO_DB_HOST}:${ZORRO_DB_PORT} ` +
        `(no TCP connection within ${CONNECT_TIMEOUT_MS}ms). ` +
        "Check the Tailscale/VPN route before retrying."
    };
  });
}
