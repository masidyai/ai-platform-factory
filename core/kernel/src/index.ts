import { Hono } from "hono";

export type Env = Record<string, unknown>;

const app = new Hono<{ Bindings: Env }>();

app.get("/health", (c) => {
  return c.json({ ok: true, service: "kernel", env: c.env["ENVIRONMENT"] ?? "unknown" });
});

export default app;
