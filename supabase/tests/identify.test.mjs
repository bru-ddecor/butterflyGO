import test from "node:test";
import assert from "node:assert/strict";
import { handler, validate } from "../functions/identify/index.ts";
const user = "00000000-0000-0000-0000-000000000001",
  id = "00000000-0000-0000-0000-000000000002";
const fixture = {
  title: "Borboleta-monarca",
  commonName: "Monarca",
  scientificName: "Danaus plexippus",
  confidence: "alta",
  category: "butterfly",
  description: "Asas com nervuras escuras.",
  curiosities: ["Algumas populações migram."],
};
const json = Response.json.bind(Response);
function mock(
  {
    owner = user,
    path = user + "/" + id + ".jpg",
    valid = true,
    code = 200,
    used = 0,
    text = JSON.stringify(fixture),
    configured = true,
  } = {},
) {
  const calls = { vision: 0, photos: 0, reservations: 0, backoff: 0 };
  const http = async (url, init) => {
    if (url.endsWith("/auth/v1/user")) {
      return json({ id: user }, { status: valid ? 200 : 401 });
    }
    if (url.includes("/rest/v1/cards?")) {
      return json([{ id, user_id: owner, photo_path: path }]);
    }
    if (url.includes("/storage/")) {
      calls.photos++;
      assert.ok(url.endsWith("/insect-photos/" + path));
      return new Response(Uint8Array.of(255, 216, 255, 2));
    }
    const data = JSON.parse(init.body);
    if (url.endsWith("_budget")) {
      if (data.p_reserve) calls.reservations++;
      return json({
        used: used + calls.reservations,
        limit: data.p_limit,
        attempt: data.p_reserve ? id : null,
        resetAt: "2026-12-29T03:00:00Z",
      });
    }
    if (url.endsWith("_finish")) {
      calls.backoff = data.p_retry_seconds;
      return json({});
    }
    assert.ok(url.endsWith("/modelo-teste:generateContent"));
    assert.equal(data.contents[0].parts[1].inlineData.mimeType, "image/jpeg");
    calls.vision++;
    return json({
      candidates: [{ finishReason: "STOP", content: { parts: [{ text }] } }],
    }, { status: code });
  };
  const run = handler(
    (k) =>
      k.startsWith("AI_")
        ? undefined
        : k === "GEMINI_MODEL"
        ? "modelo-teste"
        : k === "GEMINI_API_KEY" && !configured
        ? ""
        : "fixture",
    http,
  );
  return {
    calls,
    request: (action = "identify", auth = true) =>
      run(
        new Request("https://mock.invalid", {
          method: "POST",
          headers: auth ? { authorization: "Bearer fixture" } : {},
          body: JSON.stringify({ action, cardId: id }),
        }),
      ),
  };
}
test("consulta sem imagem e uma única chamada para resultado válido", async () => {
  const { calls, request } = mock();
  const before = await (await request("quota")).json();
  assert.equal(before.quota.limit, 5);
  assert.equal(calls.photos, 0);
  assert.equal(calls.vision, 0);
  const result = await (await request()).json();
  assert.deepEqual(result.result, fixture);
  assert.equal(result.quota.used, 1);
  assert.equal(calls.vision, 1);
  assert.equal(calls.reservations, 1);
});
test("incerteza remove espécie e títulos especulativos", () => {
  const low = validate({ ...fixture, confidence: "baixa" });
  assert.equal(low.scientificName, null);
  assert.equal(low.category, null);
  assert.equal(low.title, "");
  assert.equal(low.description, "Não foi possível identificar");
  assert.deepEqual(validate(low), low);
  assert.deepEqual(low.curiosities, []);
  assert.equal(
    validate({ ...fixture, confidence: "média" }).scientificName,
    null,
  );
  assert.throws(() => validate({ ...fixture, category: "nova" }));
  assert.throws(() => validate({ ...fixture, title: "" }));
  assert.throws(() => validate({ ...fixture, description: null }));
});
for (
  const [scenario, opts, status] of [
    ["sem sessão", { valid: false }, 401],
    ["card alheio", { owner: id }, 404],
    ["caminho alheio", { path: id + "/" + id + ".jpg" }, 404],
    ["sem chave", { configured: false }, 503],
    ["cota esgotada", { used: 5 }, 429],
  ]
) {
  test(scenario, async () => {
    const { calls, request } = mock(opts);
    assert.equal((await request()).status, status);
    assert.equal(calls.photos + calls.vision + calls.reservations, 0);
  });
}
test("sem cabeçalho de autenticação", async () =>
  assert.equal((await mock().request("identify", false)).status, 401));
for (
  const [scenario, opts, status] of [["JSON inválido", { text: "{" }, 502], [
    "falha do provedor",
    { code: 500 },
    502,
  ], ["limite do provedor", { code: 429 }, 429]]
) {
  test(scenario, async () => {
    const { calls, request } = mock(opts);
    const response = await request();
    assert.equal(response.status, status);
    const body = await response.json();
    assert.equal(body.result, undefined);
    assert.equal(body.quota.temporary, status === 429);
    assert.equal(calls.backoff, status === 429 ? 60 : 0);
    assert.equal(calls.vision, 1);
  });
}
