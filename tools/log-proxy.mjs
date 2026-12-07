// Debug helper: logs OpenAI-compatible request bodies and response text while forwarding to an upstream server.
// Usage: node tools/log-proxy.mjs <upstream-base-url> <log-dir> [port]
import { mkdirSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { join } from "node:path";

const [upstream, logDir, port = "18434"] = process.argv.slice(2);
mkdirSync(logDir, { recursive: true });
let n = 0;
createServer(async (req, res) => {
	const chunks = [];
	for await (const chunk of req) chunks.push(chunk);
	const body = Buffer.concat(chunks);
	const id = String(++n).padStart(3, "0");
	writeFileSync(join(logDir, `${id}-request.json`), body);
	const headers = { "content-type": req.headers["content-type"] ?? "application/json" };
	if (req.headers.authorization) headers.authorization = req.headers.authorization;
	const response = await fetch(upstream + req.url, {
		method: req.method,
		headers,
		...(req.method === "GET" ? {} : { body }),
	});
	const text = await response.text();
	writeFileSync(join(logDir, `${id}-response.txt`), `${response.status}\n${text}`);
	res.writeHead(response.status, { "content-type": response.headers.get("content-type") ?? "application/json" });
	res.end(text);
}).listen(Number(port), "127.0.0.1", () => console.log(`proxy on http://127.0.0.1:${port} -> ${upstream}`));
