"""Model-agnostic data agent. The model talks in JSON actions:
  {"action": "sql", "query": "..."}
  {"action": "profile", "table": "..."}          (profile condition only)
  {"action": "answer", "answer": <number or object>, "data_issues": ["..."]}
"""
import json, os, re, time, urllib.request, urllib.error, duckdb

MAX_STEPS = 10
MAX_ROWS = 30

CATALOG = {
    "fact_order_line": "One row per order line. Business key: (order_id, line_number). "
        "gross_amount: list price of the line in USD. discount: fraction 0-0.10. "
        "net_amount: gross_amount * (1 - discount), in USD. load_id/loaded_at: ETL batch metadata.",
    "dim_customer": "One row per customer. segment: market segment. nation/region: customer location.",
    "dim_product": "One row per product. brand, material, size.",
    "dim_supplier": "One row per supplier.",
}

BASE_PROMPT = """You are a data analyst agent working on a DuckDB warehouse.
Answer the user's question by querying the data. Reply with exactly ONE JSON object per turn, no other text.
Actions:
  {"action": "sql", "query": "<one DuckDB SQL query>"}   -> returns up to 30 rows
%(profile_line)s  {"action": "answer", "answer": <number, or JSON object mapping label to number>, "data_issues": [<short strings describing any data problems you noticed and handled, or [] if none>]}
Give numbers unrounded. For map answers use the labels exactly as they appear in the data (months as 1, 2, 3; customer ids as integers).
You have at most %(max_steps)d turns.
%(skeptic)s
Data catalog:
%(catalog)s
Live schema:
%(schema)s"""

PROFILE_LINE = '  {"action": "profile", "table": "<table name>"}   -> column statistics, key uniqueness, yearly trends\n'
SKEPTIC = ("Production data is often messy: before trusting a result, check whether the data "
           "has quality problems that would make a naive query wrong, handle them, and report them in data_issues.")


def live_schema(con):
    out = []
    for (t,) in con.execute("SELECT table_name FROM information_schema.tables ORDER BY 1").fetchall():
        cols = con.execute(f"DESCRIBE {t}").fetchall()
        out.append(f"{t}(" + ", ".join(f"{c[0]} {c[1]}" for c in cols) + ")")
    return "\n".join(out)


def profile(con, table):
    if not re.fullmatch(r"[A-Za-z_]+", table or ""):
        return "error: bad table name"
    try:
        cols = con.execute(f"DESCRIBE {table}").fetchall()
    except Exception as e:
        return f"error: {e}"
    n = con.execute(f"SELECT count(*) FROM {table}").fetchall()[0][0]
    lines = [f"table {table}: {n} rows"]
    for name, typ, *_ in cols:
        nulls, distinct = con.execute(
            f'SELECT count(*) - count("{name}"), count(DISTINCT "{name}") FROM {table}').fetchall()[0]
        s = f"- {name} {typ}: nulls={nulls}, distinct={distinct}"
        if any(k in typ for k in ("INT", "DECIMAL", "DOUBLE", "FLOAT")):
            mn, mx, av = con.execute(f'SELECT min("{name}"), max("{name}"), avg("{name}") FROM {table}').fetchall()[0]
            s += f", min={mn}, max={mx}, mean={float(av):.4g}"
        elif distinct <= 10:
            vals = con.execute(f'SELECT "{name}", count(*) FROM {table} GROUP BY 1 ORDER BY 2 DESC').fetchall()
            s += ", values=" + ", ".join(f"{v}:{c}" for v, c in vals)
        lines.append(s)
    names = [c[0] for c in cols]
    for key in (["order_id", "line_number"], ["customer_id"], ["product_id"], ["supplier_id"]):
        if all(k in names for k in key):
            dup = con.execute(f"SELECT count(*) FROM (SELECT {','.join(key)} FROM {table} "
                              f"GROUP BY ALL HAVING count(*) > 1)").fetchall()[0][0]
            lines.append(f"key ({', '.join(key)}): {dup} values appear more than once")
            break
    dates = [c[0] for c in cols if c[1] == "DATE"]
    nums = [c[0] for c in cols if any(k in c[1] for k in ("DECIMAL", "DOUBLE"))]
    if dates and nums:
        d = dates[0]
        rows = con.execute(f"SELECT year({d}) y, count(*), " + ", ".join(f'avg("{x}")' for x in nums) +
                           f" FROM {table} GROUP BY 1 ORDER BY 1").fetchall()
        lines.append(f"yearly trend by {d} (rows, mean of {', '.join(nums)}):")
        for r in rows:
            lines.append(f"  {r[0]}: {r[1]} rows, " + ", ".join(f"{float(v):.4g}" for v in r[2:]))
    return "\n".join(lines)


def run_sql(con, q):
    try:
        cur = con.execute(q)
        cols = [d[0] for d in cur.description] if cur.description else []
        rows = cur.fetchmany(MAX_ROWS + 1)
    except Exception as e:
        return f"error: {str(e)[:400]}"
    more = len(rows) > MAX_ROWS
    text = " | ".join(cols) + "\n" + "\n".join(" | ".join(str(v) for v in r) for r in rows[:MAX_ROWS])
    return text + ("\n... (truncated)" if more else "")


# ---------------- model backends ----------------

def _post(url, body, headers, retries=5):
    data = json.dumps(body).encode()
    for i in range(retries):
        try:
            req = urllib.request.Request(url, data=data, headers={"content-type": "application/json", **headers})
            with urllib.request.urlopen(req, timeout=300) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="ignore")[:500]
            if e.code == 400 and "temperature" in msg and "temperature" in body:
                body = {k: v for k, v in body.items() if k != "temperature"}
                data = json.dumps(body).encode()
                continue
            if e.code in (400, 401, 403, 404) or i == retries - 1:
                raise RuntimeError(f"HTTP {e.code}: {msg}")
            time.sleep(2 ** i * 3)
        except Exception:
            if i == retries - 1:
                raise
            time.sleep(2 ** i * 3)


def chat(backend, model, system, messages):
    """Returns (text, usage dict)."""
    if backend == "ollama":
        r = _post("http://localhost:11434/api/chat",
                  {"model": model, "messages": [{"role": "system", "content": system}] + messages,
                   "stream": False, "format": "json", "options": {"temperature": 0, "num_ctx": 16384}}, {})
        return r["message"]["content"], {"in": r.get("prompt_eval_count", 0), "out": r.get("eval_count", 0)}
    if backend == "anthropic":
        r = _post("https://api.anthropic.com/v1/messages",
                  {"model": model, "system": system, "messages": messages, "max_tokens": 2048, "temperature": 0},
                  {"x-api-key": os.environ["ANTHROPIC_API_KEY"], "anthropic-version": "2023-06-01"})
        text = "".join(b.get("text", "") for b in r["content"])
        return text, {"in": r["usage"]["input_tokens"], "out": r["usage"]["output_tokens"]}
    if backend == "openai":
        r = _post("https://api.openai.com/v1/chat/completions",
                  {"model": model, "messages": [{"role": "system", "content": system}] + messages,
                   "response_format": {"type": "json_object"}},
                  {"authorization": "Bearer " + os.environ["OPENAI_API_KEY"]})
        return r["choices"][0]["message"]["content"], {"in": r["usage"]["prompt_tokens"],
                                                       "out": r["usage"]["completion_tokens"]}
    if backend == "gemini":
        r = _post(f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key=" +
                  os.environ["GEMINI_API_KEY"],
                  {"systemInstruction": {"parts": [{"text": system}]},
                   "contents": [{"role": "model" if m["role"] == "assistant" else "user",
                                 "parts": [{"text": m["content"]}]} for m in messages],
                   "generationConfig": {"temperature": 0, "responseMimeType": "application/json"}}, {})
        text = "".join(p.get("text", "") for p in r["candidates"][0]["content"]["parts"])
        u = r.get("usageMetadata", {})
        return text, {"in": u.get("promptTokenCount", 0), "out": u.get("candidatesTokenCount", 0)}
    raise ValueError(backend)


def parse_action(text):
    text = text.strip()
    m = re.search(r"\{.*\}", text, re.S)
    if not m:
        return None
    try:
        return json.loads(m.group(0))
    except json.JSONDecodeError:
        return None


def solve(backend, model, db_path, question, condition, scripted=None):
    con = duckdb.connect(db_path, read_only=True)
    system = BASE_PROMPT % dict(
        profile_line=PROFILE_LINE if condition in ("profile", "auto_profile") else "",
        max_steps=MAX_STEPS,
        skeptic=SKEPTIC if condition in ("skeptic", "profile", "auto_profile") else "",
        catalog="\n".join(f"{k}: {v}" for k, v in CATALOG.items()),
        schema=live_schema(con))
    first = question
    if condition == "auto_profile":
        tables = [t for (t,) in con.execute("SELECT table_name FROM information_schema.tables ORDER BY 1").fetchall()]
        first += ("\n\nAutomatic data profile of every table, generated by the platform before you start "
                  "(read it for anything that could make a naive query wrong):\n\n" +
                  "\n\n".join(profile(con, t) for t in tables))
    messages = [{"role": "user", "content": first}]
    trace, usage = [], {"in": 0, "out": 0}
    final = None
    for step in range(MAX_STEPS):
        if scripted:
            text, u = scripted(step, trace), {"in": 0, "out": 0}
        else:
            text, u = chat(backend, model, system, messages)
        usage["in"] += u["in"]; usage["out"] += u["out"]
        act = parse_action(text)
        messages.append({"role": "assistant", "content": text})
        if not act or "action" not in act:
            obs = 'error: reply with one JSON object containing an "action" field'
        elif act["action"] == "answer":
            final = act
            trace.append({"act": act})
            break
        elif act["action"] == "sql":
            obs = run_sql(con, act.get("query", ""))
        elif act["action"] == "profile" and condition in ("profile", "auto_profile"):
            obs = profile(con, act.get("table", ""))
        else:
            obs = "error: unknown action"
        trace.append({"act": act, "raw": None if act else text[:500], "obs": obs[:3000]})
        if step == MAX_STEPS - 2:
            obs += "\n\nYou have one turn left: reply with the answer action now."
        messages.append({"role": "user", "content": obs})
    con.close()
    return {"final": final, "steps": len(trace), "usage": usage, "trace": trace}
