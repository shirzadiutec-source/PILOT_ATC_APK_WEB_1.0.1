import json
import urllib.parse
import urllib.request
from datetime import datetime, timezone

ICAOS = [
    "OIIE", "OIII", "OIMM", "OISS", "OIFM", "OITT", "OIKB", "OIAW",
    "OIBK", "OIZH", "OIBB", "OIKK", "OIGG", "OINZ", "OITY",
    "OMDB", "OTHH", "OKBK", "LTFM", "ORBI", "OEJN", "OMAA", "OOMS",
    "OPIS", "UBBB", "EGLL", "LFPG", "EDDF", "KJFK", "KLAX", "RJTT"
]
BASE = "https://aviationweather.gov/api/data/"
HEADERS = {"User-Agent": "PILOT-ATC-Information-Center/1.0.1 (aviation weather display)"}

def fetch(endpoint, params):
    url = BASE + endpoint + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers=HEADERS)
    try:
        with urllib.request.urlopen(req, timeout=35) as response:
            if response.status == 204:
                return []
            payload = response.read().decode("utf-8")
            return json.loads(payload) if payload.strip() else []
    except Exception as exc:
        print(f"WARNING: {endpoint} request failed: {exc}")
        return []

def index_reports(rows, field_candidates):
    indexed = {}
    if not isinstance(rows, list):
        return indexed
    for row in rows:
        if not isinstance(row, dict):
            continue
        icao = str(row.get("icaoId") or row.get("stationId") or row.get("station") or "").upper()
        raw = ""
        for field in field_candidates:
            value = row.get(field)
            if isinstance(value, str) and value.strip():
                raw = value.strip()
                break
        if icao and raw:
            indexed[icao] = raw
    return indexed

def main():
    ids = ",".join(ICAOS)
    metars = fetch("metar", {"ids": ids, "format": "json"})
    tafs = fetch("taf", {"ids": ids, "format": "json"})
    sigmets = fetch("isigmet", {"format": "json"})
    data = {
        "source": "AviationWeather.gov / NOAA-NWS",
        "updatedAt": datetime.now(timezone.utc).isoformat(),
        "metar": index_reports(metars, ["rawOb", "rawText", "raw"]),
        "taf": index_reports(tafs, ["rawTAF", "rawTaf", "rawText", "raw"]),
        "sigmet": []
    }
    if isinstance(sigmets, list):
        for item in sigmets:
            if isinstance(item, dict):
                raw = next((item.get(k) for k in ("rawAirSigmet", "rawSigmet", "rawText", "raw") if isinstance(item.get(k), str) and item.get(k).strip()), None)
                if raw:
                    data["sigmet"].append(raw.strip())
    if not data["metar"] and not data["taf"]:
        raise RuntimeError("Aviation Weather Center returned no METAR or TAF records; refusing to publish an empty feed.")
    with open("/tmp/aviation.json", "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
    print(f"Published candidate feed: {len(data['metar'])} METAR, {len(data['taf'])} TAF, {len(data['sigmet'])} SIGMET")

if __name__ == "__main__":
    main()
