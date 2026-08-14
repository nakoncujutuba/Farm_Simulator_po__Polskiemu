const EVENT_NAMES = new Set(["install", "session", "play"]);
const PLATFORMS = new Set(["web", "android", "windows", "linux", "unknown"]);

function corsHeaders(request, env) {
  const origin = request.headers.get("Origin") || "";
  const allowed = env.ALLOWED_ORIGIN || "*";
  return {
    "Access-Control-Allow-Origin": allowed === "*" ? "*" : allowed,
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Cache-Control": "no-store",
    "Content-Type": "application/json; charset=utf-8",
  };
}

function isOriginAllowed(request, env) {
  const origin = request.headers.get("Origin") || "";
  const allowed = env.ALLOWED_ORIGIN || "*";
  // Aplikacja natywna (Windows/APK) nie wysyła nagłówka Origin.
  return allowed === "*" || origin === "" || origin === allowed;
}

function json(request, env, body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: corsHeaders(request, env),
  });
}

async function sha256(value) {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return [...new Uint8Array(digest)]
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

function validToken(value, min, max) {
  return typeof value === "string" && value.length >= min && value.length <= max
    && /^[a-zA-Z0-9._-]+$/.test(value);
}

function countryCode(request) {
  const value = String(request.cf?.country || "XX").toUpperCase();
  return /^[A-Z]{2}$/.test(value) ? value : "XX";
}

async function recordEvent(request, env) {
  if (!env.INGEST_KEY) {
    return json(request, env, { error: "server_not_configured" }, 503);
  }
  const contentLength = Number(request.headers.get("Content-Length") || "0");
  if (contentLength > 4096) {
    return json(request, env, { error: "payload_too_large" }, 413);
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return json(request, env, { error: "invalid_json" }, 400);
  }

  const kind = String(body.event || "");
  const platform = PLATFORMS.has(String(body.platform))
    ? String(body.platform)
    : "unknown";
  if (body.project_key !== env.INGEST_KEY) {
    return json(request, env, { error: "invalid_project_key" }, 401);
  }
  if (!EVENT_NAMES.has(kind)) {
    return json(request, env, { error: "invalid_event_name" }, 400);
  }
  if (!validToken(body.event_id, 24, 80)) {
    return json(request, env, { error: "invalid_event_id" }, 400);
  }
  if (!validToken(body.install_id, 24, 80)) {
    return json(request, env, { error: "invalid_install_id" }, 400);
  }
  if (!validToken(body.session_id, 24, 80)) {
    return json(request, env, { error: "invalid_session_id" }, 400);
  }

  const installHash = await sha256(body.install_id);
  const build = String(body.build || "unknown").slice(0, 64);
  const country = countryCode(request);
  const eventResult = await env.DB.prepare(
    `INSERT OR IGNORE INTO events
      (event_id, kind, install_hash, platform, build, country_code)
     VALUES (?, ?, ?, ?, ?, ?)`
  ).bind(body.event_id, kind, installHash, platform, build, country).run();

  if (kind === "install") {
    await env.DB.prepare(
      `INSERT OR IGNORE INTO installations
        (install_hash, platform, first_build, country_code)
       VALUES (?, ?, ?, ?)`
    ).bind(installHash, platform, build, country).run();
  }

  // Odświeżaj kraj także dla wcześniejszych instalacji. Dzięki temu rekordy
  // sprzed migracji dostaną kraj przy kolejnej sesji bez ponownej instalacji.
  await env.DB.prepare(
    "UPDATE installations SET country_code = ? WHERE install_hash = ?"
  ).bind(country, installHash).run();

  return json(request, env, {
    ok: true,
    accepted: Number(eventResult.meta?.changes || 0) > 0,
  });
}

async function readStats(request, env) {
  const [installRow, totals, platforms, countries, sessionsByCountry, recent] =
    await Promise.all([
      env.DB.prepare("SELECT COUNT(*) AS total FROM installations").first(),
      env.DB.prepare(
        `SELECT kind, COUNT(*) AS total
         FROM events GROUP BY kind ORDER BY kind`
      ).all(),
      env.DB.prepare(
        `SELECT platform, COUNT(*) AS total
         FROM installations GROUP BY platform ORDER BY total DESC`
      ).all(),
      env.DB.prepare(
        `SELECT country_code AS country, COUNT(*) AS total
         FROM installations GROUP BY country_code ORDER BY total DESC, country`
      ).all(),
      env.DB.prepare(
        `SELECT country_code AS country, COUNT(*) AS total
         FROM events WHERE kind = 'session'
         GROUP BY country_code ORDER BY total DESC, country`
      ).all(),
      env.DB.prepare(
        `SELECT substr(created_at, 1, 10) AS day, kind, COUNT(*) AS total
         FROM events
         WHERE created_at >= datetime('now', '-30 days')
         GROUP BY day, kind ORDER BY day DESC, kind`
      ).all(),
    ]);
  const eventTotals = { sessions: 0, plays: 0 };
  for (const row of totals.results) {
    if (row.kind === "session") eventTotals.sessions = row.total;
    if (row.kind === "play") eventTotals.plays = row.total;
  }
  return json(request, env, {
    unique_installations: installRow?.total || 0,
    sessions: eventTotals.sessions,
    games_started: eventTotals.plays,
    installations_by_platform: platforms.results,
    installations_by_country: countries.results,
    sessions_by_country: sessionsByCountry.results,
    last_30_days: recent.results,
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (!isOriginAllowed(request, env)) {
      return json(request, env, { error: "origin_not_allowed" }, 403);
    }
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders(request, env) });
    }
    if (request.method === "POST" && url.pathname === "/event") {
      return recordEvent(request, env);
    }
    if (request.method === "GET" && url.pathname === "/stats") {
      return readStats(request, env);
    }
    if (request.method === "GET" && url.pathname === "/") {
      return json(request, env, {
        service: "Farm Simulator XDD anonymous counter",
        status: "ok",
        stats: "/stats",
      });
    }
    return json(request, env, { error: "not_found" }, 404);
  },
};
