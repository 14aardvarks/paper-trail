// Downloads the budget from the Actual server with an API key and prints the path of db.sqlite.
import * as api from "@actual-app/api";
import fs from "node:fs";
import path from "node:path";

const [dir] = process.argv.slice(2);
const { ACTUAL_URL, ACTUAL_API_KEY, ACTUAL_SYNC_ID } = process.env;
if (!dir || !ACTUAL_URL || !ACTUAL_API_KEY || !ACTUAL_SYNC_ID) {
  console.error("Set ACTUAL_URL, ACTUAL_API_KEY and ACTUAL_SYNC_ID");
  process.exit(2);
}

function findDb(d) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) { const r = findDb(p); if (r) return r; }
    else if (e.name === "db.sqlite") return p;
  }
  return null;
}

try {
  await api.init({ dataDir: dir, serverURL: ACTUAL_URL, sessionToken: ACTUAL_API_KEY });
  await api.downloadBudget(ACTUAL_SYNC_ID);
  await api.shutdown();
  const db = findDb(dir);
  if (!db) throw new Error("db.sqlite not found after download");
  console.log(db);
} catch (e) {
  console.error(e && e.message ? e.message : String(e));
  process.exit(1);
}
