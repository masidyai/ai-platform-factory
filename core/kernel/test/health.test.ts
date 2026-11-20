import { describe, it, expect } from "vitest";
import { createExecutionContext, waitOnExecutionContext, env } from "cloudflare:test";
import app from "../src/index";

describe("GET /health", () => {
  it("returns 200 with ok:true and service:kernel", async () => {
    const ctx = createExecutionContext();
    const req = new Request("http://localhost/health");
    const res = await app.fetch(req, env, ctx);
    await waitOnExecutionContext(ctx);

    expect(res.status).toBe(200);
    const body = await res.json() as Record<string, unknown>;
    expect(body["ok"]).toBe(true);
    expect(body["service"]).toBe("kernel");
  });

  it("returns 404 for unknown routes", async () => {
    const ctx = createExecutionContext();
    const req = new Request("http://localhost/does-not-exist");
    const res = await app.fetch(req, env, ctx);
    await waitOnExecutionContext(ctx);

    expect(res.status).toBe(404);
  });
});
