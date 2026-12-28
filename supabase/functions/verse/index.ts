// O cliente só pode pedir um sorteio, nunca uma passagem arbitrária.
const references = [
  'GEN.1.1',
  'GEN.1.27',
  'EXO.20.12',
  'LEV.19.32',
  'NUM.6.24',
  'DEU.6.5',
  '1SA.2.2',
  '2SA.22.31',
  '1CH.16.34',
  'JOB.28.28',
  'PSA.19.1',
  'PSA.24.1',
  'PSA.34.8',
  'PSA.46.1',
  'PSA.56.3',
  'PSA.90.12',
  'PSA.119.105',
  'PSA.121.2',
  'PSA.150.6',
  'PRO.10.12',
  'PRO.12.18',
  'PRO.15.1',
  'PRO.16.9',
  'PRO.17.17',
  'PRO.18.13',
  'PRO.27.17',
  'ECC.3.1',
  'ECC.7.9',
  'ISA.40.8',
  'ISA.55.6',
  'JER.17.7',
  'HAB.2.14',
  'MAT.5.7',
  'MAT.5.9',
  'MAT.6.21',
  'MAT.7.7',
  'MAT.11.28',
  'MAT.24.35',
  'MRK.8.36',
  'LUK.6.31',
  'LUK.16.10',
  'JHN.3.16',
  'JHN.15.12',
  'ROM.12.15',
  'ROM.12.21',
  '1CO.16.14',
  'GAL.6.2',
  'EPH.4.26',
  'PHP.4.4',
  'COL.3.23',
  '1TH.5.17',
  '2TI.1.7',
  'HEB.13.8',
  'JAS.3.18',
  '1PE.4.9',
  '1JN.4.19',
];

const headers = {
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "private, no-store",
};
const reply = (status: number, body: unknown = {}) =>
  new Response(JSON.stringify(body), { status, headers });

async function bible(path: string, key: string) {
  const response = await fetch("https://api.youversion.com/v1/bibles/129" + path, {
    headers: { "x-yvp-app-key": key, Accept: "application/json" },
    signal: AbortSignal.timeout(4500),
    redirect: "error",
    cache: "no-store",
  });
  if (!response.ok) throw new Error("YouVersion indisponível");
  return await response.json();
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return reply(405);
  const authorization = req.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) return reply(401);
  try {
    const user = await fetch(Deno.env.get("SUPABASE_URL") + "/auth/v1/user", {
      headers: { Authorization: authorization, apikey: Deno.env.get("SUPABASE_ANON_KEY")! },
      signal: AbortSignal.timeout(4000),
      redirect: "error",
    });
    if (!user.ok || !(await user.json()).id) return reply(401);
    const key = Deno.env.get("YOUVERSION_APP_KEY");
    if (!key) return reply(503);
    const last = (await req.json()).last;
    const version = await bible("", key);
    const names = [version.localized_abbreviation, version.abbreviation];
    if (version.id !== 129 || !names.includes("NVI") ||
        !/^pt(-|$)/i.test(version.language_tag) ||
        typeof version.copyright !== "string" || !version.copyright.trim()) {
      return reply(502);
    }
    const choices = references.filter(id => id !== last);
    const query = "?format=text&include_notes=false&include_headings=false&include_verse_numbers=false";
    for (let attempt = 0; attempt < 3; attempt++) {
      const [id] = choices.splice(Math.floor(Math.random() * choices.length), 1);
      const passage = await bible("/passages/" + id + query, key);
      const { content, reference } = passage;
      if (passage.id !== id || typeof reference !== "string" || !reference.trim() ||
          typeof content !== "string" || !content.trim() || content.length > 200 ||
          content.includes("<") || /[,;:]\s*$/.test(content)) continue;
      return reply(200, { id, text: content, reference, copyright: version.copyright,
        translation: "NVI", bibleId: 129 });
    }
    return reply(503);
  } catch {
    // Nunca registrar a resposta, o token ou o texto bíblico.
    return reply(502);
  }
});
