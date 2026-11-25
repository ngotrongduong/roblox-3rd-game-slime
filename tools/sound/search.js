// Finds sounds in Roblox's own licensed audio (free in any experience), never the ripped audio of the open store.
//   node tools/sound/search.js "<keyword>" [count] [creator]
//   node tools/sound/search.js "id:<id>+<id>+..."        (names, lengths and creators of given ids)
// creator: sfx (ProSoundEffects, the default), apm (APMOfficial music), distrokid (DistrokidOfficial music), a user id,
// or any (every creator: only to look, never to use).
// Prints: id, length in seconds, creator, name.
const Creators = { sfx: "7462895450", apm: "7462718749", distrokid: "7135127272" };
const kw = process.argv[2] || "whoosh";
const count = Number(process.argv[3] || 30);
const who = process.argv[4] || "sfx";

async function details(ids) {
	const r = await fetch(`https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=${ids.join(",")}`);
	const j = await r.json();
	for (const it of j.data || []) {
		const a = it.asset || {};
		const c = it.creator || {};
		console.log(`${a.id}\t${a.duration ?? "?"}s\t${c.name}\t${a.name}`);
		const m = a.audioDetails || {};
		if (m.audioType === "Music") {
			const info = ((a.description || "").match(/Album Info: (.*)/) || [])[1] || "";
			const first = (a.description || "").split("\n")[0].slice(0, 40);
			console.log(`\t\t${first} | ${m.musicGenre || ""} | ${(m.tags || []).join(", ")} | ${m.musicAlbum || ""}: ${info.slice(0, 140)}`);
		}
	}
}

async function main() {
	if (kw.startsWith("id:")) return details(kw.slice(3).split("+"));
	let url = `https://apis.roblox.com/toolbox-service/v1/marketplace/3?keyword=${encodeURIComponent(kw)}&num=${count}`;
	if (who !== "any") url += `&creatorTargetId=${Creators[who] || who}&creatorType=User`;
	const r = await fetch(url);
	const j = await r.json();
	const ids = (j.data || []).map((d) => d.id);
	console.log(`[${kw}] ${j.totalResults ?? 0} found, showing ${ids.length}`);
	if (ids.length) await details(ids);
}

main().catch((e) => console.log("ERR", e.message));
