const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Authorization, Content-Type",
};

interface Env {
  APPLICATIONS: DurableObjectNamespace;
  EXPO_PUBLIC_TOOLKIT_URL: string;
  EXPO_PUBLIC_RORK_TOOLKIT_SECRET_KEY: string;
}

const DOC_KINDS = ["photo", "id", "license"] as const;

interface DocInput { mime: string; dataBase64: string }
interface ApplicationInput {
  businessName: string; category: string; area: string; phone: string;
  email: string; description: string; idType: string;
  documents: Record<string, DocInput>;
}

function json(body: unknown, status = 200): Response {
  return Response.json(body, { status, headers: CORS_HEADERS });
}

/** Decodes base64 (with or without a data: prefix) into bytes. */
function decodeBase64(input: string): Uint8Array {
  const cleaned = input.replace(/^data:[^,]*,/, "").replace(/\s/g, "");
  const binary = atob(cleaned);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

async function sendApplicationEmail(env: Env, origin: string, app: Record<string, unknown>): Promise<boolean> {
  const base = `${origin}/provider-applications/${String(app.id)}/documents`;
  const token = String(app.token);
  const link = (kind: string) => `${base}/${kind}?token=${token}`;
  const fields = [
    { label: "Business name", value: String(app.businessName ?? "") },
    { label: "Service category", value: String(app.category ?? "") },
    { label: "Primary area", value: String(app.area ?? "") },
    { label: "Phone", value: String(app.phone ?? "") },
    { label: "Applicant email", value: String(app.email ?? "") },
    { label: "Description", value: String(app.description ?? "") },
    { label: "ID type", value: String(app.idType ?? "") },
    { label: "Profile photo", value: link("photo") },
    { label: "ID document", value: link("id") },
    { label: "Business license / work permit", value: link("license") },
    { label: "Application reference", value: String(app.id) },
  ];
  try {
    const res = await fetch(`${env.EXPO_PUBLIC_TOOLKIT_URL}/v2/email/form-submission`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${env.EXPO_PUBLIC_RORK_TOOLKIT_SECRET_KEY}`,
      },
      body: JSON.stringify({ form: "New provider application — Jack of all Trades", fields }),
    });
    return res.ok;
  } catch {
    return false;
  }
}

/**
 * Single inbox holding every provider application plus its document photos.
 * Saves first, then emails the owner; an alarm retries unsent emails.
 */
export class ApplicationInbox implements DurableObject {
  private sql: SqlStorage;

  constructor(private ctx: DurableObjectState, private env: Env) {
    this.sql = ctx.storage.sql;
    this.sql.exec(
      "CREATE TABLE IF NOT EXISTS applications (id TEXT PRIMARY KEY, token TEXT NOT NULL, origin TEXT NOT NULL, payload TEXT NOT NULL, emailed INTEGER NOT NULL DEFAULT 0, attempts INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL)",
    );
    this.sql.exec(
      "CREATE TABLE IF NOT EXISTS documents (application_id TEXT NOT NULL, kind TEXT NOT NULL, mime TEXT NOT NULL, data BLOB NOT NULL, PRIMARY KEY (application_id, kind))",
    );
  }

  private async retryPending(): Promise<void> {
    const rows = this.sql.exec(
      "SELECT id, payload, origin, attempts FROM applications WHERE emailed = 0 ORDER BY created_at ASC LIMIT 20",
    ).toArray();
    let anyLeft = false;
    for (const row of rows) {
      const attempted = Number(row.attempts) + 1;
      this.sql.exec("UPDATE applications SET attempts = ? WHERE id = ?", attempted, row.id);
      const app = JSON.parse(String(row.payload)) as Record<string, unknown>;
      const sent = await sendApplicationEmail(this.env, String(row.origin), app);
      if (sent) {
        this.sql.exec("UPDATE applications SET emailed = 1 WHERE id = ?", row.id);
      } else if (attempted < 10) {
        anyLeft = true;
      }
    }
    if (anyLeft) await this.ctx.storage.setAlarm(Date.now() + 15 * 60 * 1000);
  }

  async alarm(): Promise<void> {
    await this.retryPending();
  }

  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);

    if (url.pathname === "/submit" && request.method === "POST") {
      const body = (await request.json()) as {
        origin: string; id: string; token: string; application: ApplicationInput;
      };
      const record = { id: body.id, token: body.token, ...body.application, documents: undefined };
      this.sql.exec(
        "INSERT INTO applications (id, token, origin, payload, emailed, attempts, created_at) VALUES (?, ?, ?, ?, 0, 0, ?)",
        body.id, body.token, body.origin, JSON.stringify(record), Date.now(),
      );
      for (const kind of DOC_KINDS) {
        const doc = body.application.documents[kind];
        this.sql.exec(
          "INSERT OR REPLACE INTO documents (application_id, kind, mime, data) VALUES (?, ?, ?, ?)",
          body.id, kind, doc.mime || "image/jpeg", decodeBase64(doc.dataBase64),
        );
      }
      const sent = await sendApplicationEmail(this.env, body.origin, record);
      if (sent) {
        this.sql.exec("UPDATE applications SET emailed = 1 WHERE id = ?", body.id);
      } else {
        await this.ctx.storage.setAlarm(Date.now() + 5 * 60 * 1000);
      }
      return json({ id: body.id, emailed: sent });
    }

    if (url.pathname === "/document" && request.method === "GET") {
      const id = url.searchParams.get("id") ?? "";
      const kind = url.searchParams.get("kind") ?? "";
      const token = url.searchParams.get("token") ?? "";
      const owner = this.sql.exec("SELECT token FROM applications WHERE id = ?", id).toArray()[0];
      if (!owner || String(owner.token) !== token || !(DOC_KINDS as readonly string[]).includes(kind)) {
        return json({ error: "not_found" }, 404);
      }
      const doc = this.sql.exec(
        "SELECT mime, data FROM documents WHERE application_id = ? AND kind = ?", id, kind,
      ).toArray()[0];
      if (!doc) return json({ error: "not_found" }, 404);
      return new Response(doc.data as ArrayBuffer, {
        headers: {
          "Content-Type": String(doc.mime),
          "Cache-Control": "private, no-store",
          ...CORS_HEADERS,
        },
      });
    }

    return json({ error: "not_found" }, 404);
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    const url = new URL(request.url);
    const stub = env.APPLICATIONS.get(env.APPLICATIONS.idFromName("inbox"));

    if (url.pathname === "/ping") {
      return json({ ok: true, now: new Date().toISOString() });
    }

    if (url.pathname === "/provider-applications" && request.method === "POST") {
      let input: ApplicationInput;
      try {
        input = (await request.json()) as ApplicationInput;
      } catch {
        return json({ error: "invalid_json" }, 400);
      }
      const required = [input.businessName, input.category, input.area, input.phone, input.email];
      if (required.some((v) => typeof v !== "string" || v.trim() === "") || !input.email.includes("@")) {
        return json({ error: "missing_fields" }, 400);
      }
      for (const kind of DOC_KINDS) {
        const doc = input.documents?.[kind];
        if (!doc || typeof doc.dataBase64 !== "string" || doc.dataBase64.length < 100) {
          return json({ error: "missing_document", kind }, 400);
        }
        if (doc.dataBase64.length > 2_500_000) {
          return json({ error: "document_too_large", kind }, 413);
        }
      }
      const id = crypto.randomUUID();
      const token = Array.from(crypto.getRandomValues(new Uint8Array(24)))
        .map((b) => b.toString(16).padStart(2, "0")).join("");
      const origin = url.origin;
      const res = await stub.fetch("https://inbox/submit", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ origin, id, token, application: input }),
      });
      const data = (await res.json()) as { id: string; emailed: boolean };
      return json({ ok: true, id: data.id, emailed: data.emailed }, 201);
    }

    const docMatch = url.pathname.match(/^\/provider-applications\/([^/]+)\/documents\/(photo|id|license)$/);
    if (docMatch && request.method === "GET") {
      const params = new URLSearchParams({
        id: docMatch[1], kind: docMatch[2], token: url.searchParams.get("token") ?? "",
      });
      const res = await stub.fetch(`https://inbox/document?${params.toString()}`);
      return new Response(res.body, { status: res.status, headers: res.headers });
    }

    return json({ error: "not_found" }, 404);
  },
};
