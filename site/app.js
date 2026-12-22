import { $, $$, esc, cobol, json } from "./kit.js";
import { card } from "./card.js";

const site = await json("data/site.json");
$("[data-commit]").textContent = site.commit.slice(0, 7);
$("[data-commit]").href = `https://github.com/cobolverse/punchcard/commit/${site.commit}`;

function punch() {
  const { svg, odd } = card($("#keys").value);
  $("#card").innerHTML = svg;
  $("#odd").textContent = odd.length ? `The 029 keypunch has no key for ${[...new Set(odd)].join(" ")}. Those columns are blank.` : "";
}
$("#keys").addEventListener("input", punch);
punch();

$("#raise").innerHTML = site.raises.map((r) => `<option value="${r}" ${r === "4.25" ? "selected" : ""}>${r}%</option>`).join("");
$("#year").innerHTML = site.years.map((y) => `<option>${y}</option>`).join("");

/** The little Markdown the example writes: a heading, a table and emphasis. */
function markdown(text) {
  const inline = (s) => esc(s).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>");
  const lines = text.split("\n"), rows = lines.filter((l) => l.startsWith("|") && !l.startsWith("|---"));
  const cells = (l, tag) => `<tr>${l.split("|").slice(1, -1).map((c) => `<${tag}>${inline(c.trim())}</${tag}>`).join("")}</tr>`;
  const title = lines.find((l) => l.startsWith("## "))?.slice(3) ?? "", rest = lines.filter((l) => l && !/^[|#]/.test(l)).join(" ").replace(/^_|_$/g, "");
  return `<h3>${inline(title)}</h3><table>${rows.map((l, i) => cells(l, i ? "td" : "th")).join("")}</table><p><i>${inline(rest)}</i></p>`;
}

function submit() {
  const prog = $("#prog").value, raise = $("#raise").value, year = $("#year").value, pay = prog === "payroll";
  $$(".pay").forEach((l) => { l.hidden = !pay; });
  const run = site.runs[pay ? `payroll ${raise} ${year}` : prog];
  $("#yaml").textContent = `- uses: cobolverse/punchcard@main\n  with:\n    program: examples/${prog}.cbl` + (pay ? `\n    inputs: |\n      raise-pct=${raise}\n      fiscal-year=${year}` : "");
  $("#srcname").textContent = `${prog}.cbl`;
  $("#src").innerHTML = cobol(site.sources[prog]);
  $("#rc").textContent = run.rc ? `The step failed with return code ${run.rc}` : "The step passed with return code 0";
  $("#log").innerHTML = run.log.trimEnd().split("\n").map((l) => {
    const m = /^::(notice|warning|error|group|endgroup|debug)(?: ([^:]*(?:::)?[^:]*?))?::(.*)$/.exec(l);
    if (!m) return esc(l);
    if (m[1] === "endgroup") return "";
    if (m[1] === "group") return `<b>${esc(m[3])}</b>`;
    const at = /file=(?:.*\/)?([^,/]+),line=(\d+)/.exec(m[2] ?? "");
    return `<span class="${{ notice: "note", warning: "warn", error: "err" }[m[1]] ?? ""}">${m[1] === "notice" ? "Notice" : m[1] === "warning" ? "Warning" : "Error"}${at ? ` at ${esc(at[1])} line ${at[2]}` : ""}: ${esc(m[3])}</span>`;
  }).filter(Boolean).join("\n");
  const outs = Object.entries(run.outputs);
  $("#after").innerHTML = (run.summary ? markdown(run.summary) : "") + (outs.length ? `<h3>Outputs</h3><table>${outs.map(([k, v]) => `<tr><td><code>${esc(k)}</code></td><td>${esc(v)}</td></tr>`).join("")}</table>` : "");
}
for (const id of ["#prog", "#raise", "#year"]) $(id).addEventListener("change", submit);
submit();
