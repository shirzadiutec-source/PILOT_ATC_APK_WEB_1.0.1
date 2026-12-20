import gzip
import json
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone

BASE = "https://aviationweather.gov"
HEADERS = {
    "User-Agent": "PILOT-ATC-Information-Center/1.0.2 (worldwide aviation weather cache)"
}

def download(url, timeout=90):
    request = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(request, timeout=timeout) as response:
        if response.status != 200:
            raise RuntimeError(f"HTTP {response.status} for {url}")
        return response.read()

def local_name(tag):
    return tag.rsplit("}", 1)[-1].lower()

def parse_global_cache(filename, record_tag, raw_fields):
    url = f"{BASE}/data/cache/{filename}"
    compressed = download(url)
    xml_bytes = gzip.decompress(compressed)
    root = ET.fromstring(xml_bytes)
    indexed = {}
    for record in root.iter():
        if local_name(record.tag) != record_tag.lower():
            continue
        fields = {}
        for child in record.iter():
            name = local_name(child.tag)
            if child.text and child.text.strip():
                fields[name] = child.text.strip()
        icao = (fields.get("station_id") or fields.get("icao_id") or
                fields.get("station") or "").upper()
        raw = next((fields.get(k.lower()) for k in raw_fields
                    if fields.get(k.lower())), None)
        if icao and raw and len(icao) == 4:
            indexed[icao] = raw
    if not indexed:
        raise RuntimeError(f"No {record_tag} records parsed from {filename}")
    return indexed

def fetch_sigmets():
    url = f"{BASE}/api/data/isigmet?format=json"
    try:
        payload = json.loads(download(url, timeout=60).decode("utf-8"))
    except Exception as exc:
        print(f"WARNING: SIGMET request failed: {exc}")
        return []
    output = []
    if isinstance(payload, list):
        for item in payload:
            if isinstance(item, dict):
                raw = next((item.get(k) for k in
                    ("rawAirSigmet", "rawSigmet", "rawText", "raw")
                    if isinstance(item.get(k), str) and item.get(k).strip()), None)
                if raw:
                    output.append(raw.strip())
    return output

def main():
    # NOAA/NWS recommends its complete cache files for broad/global datasets.
    # This avoids a fixed list of airports and avoids browser-to-NOAA requests.
    metars = parse_global_cache(
        "metars.cache.xml.gz", "METAR", ("raw_text", "raw_ob", "raw")
    )
    tafs = parse_global_cache(
        "tafs.cache.xml.gz", "TAF", ("raw_text", "raw_taf", "raw")
    )
    sigmets = fetch_sigmets()
    data = {
        "source": "AviationWeather.gov / NOAA-NWS",
        "coverage": "Worldwide current reports available in the official cache",
        "updatedAt": datetime.now(timezone.utc).isoformat(),
        "metar": metars,
        "taf": tafs,
        "sigmet": sigmets
    }
    with open("/tmp/aviation.json", "w", encoding="utf-8") as output:
        json.dump(data, output, ensure_ascii=False, separators=(",", ":"))
    print(
        f"Worldwide feed ready: {len(metars)} METAR, "
        f"{len(tafs)} TAF, {len(sigmets)} SIGMET"
    )

if __name__ == "__main__":
    main()
