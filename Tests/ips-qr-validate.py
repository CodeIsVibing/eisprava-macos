# Sends IPS QR texts (separated by a line "---") to the NBS validator and prints its verdict.
import sys, json, urllib.request
texts = open(sys.argv[1], encoding="utf-8").read().split("\n---\n")
for t in texts:
    req = urllib.request.Request("https://nbs.rs/QRcode/api/qr/v1/validate", data=t.encode("utf-8"),
                                 headers={"Content-Type": "text/plain; charset=utf-8"}, method="POST")
    try:
        body = urllib.request.urlopen(req, timeout=20).read().decode()
    except urllib.error.HTTPError as e:
        body = f"HTTP {e.code}: {e.read().decode()[:300]}"
    try:
        j = json.loads(body); print(t.split("|")[3], t.split("|")[5], "=>", json.dumps(j.get("s"), ensure_ascii=False), j.get("e") or "")
    except Exception:
        print(t[:40], "=>", body[:300])
