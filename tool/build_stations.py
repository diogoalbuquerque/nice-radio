#!/usr/bin/env python3
"""Builds the station lists and logos the app downloads from Cloudflare Pages.

Run by .github/workflows/stations.yml (weekly, on demand, and on every push that
touches stations/overrides.json or stations/custom_logos/). Locally:
`python3 tool/build_stations.py --site build/stations-site`. Needs Pillow.

Steps:
  1. validate stations/overrides.json (fails before any network call);
  2. list each Brazilian state's stations from Radio Browser (same query the app
     used), dropping the ones its substring search pulls in from other states,
     then each other country's (one request per country, split into regions here);
  3. apply the overrides (hide / rename / stream / add);
  4. find a logo for every station, into stations/logos/<id>.png (incremental;
     stations/custom_logos/<id>.png always wins);
  5. write stations/lists/<code>.json (committed: the weekly diff) and, with
     --site, the folder that gets deployed: v1/<code>.json + v1/logos/<id>-<hash>.png,
     plus robots.txt (blocks search engines) and favicon.ico (the app icon).

List codes: a Brazilian state is its bare UF ("SP", what installed apps ask for),
a country is its ISO code ("UY") and a region is "<country>-<region>" ("US-CA"),
prefixed because bare US codes (PA, SC, MA, AL...) are also Brazilian UFs.

Safety: a list whose listing failed, or shrank below half of what is
published, keeps its published stations (overrides still apply), so one bad
Radio Browser day never empties the app. Logos are only deleted after a
complete listing.

Published JSON keeps Radio Browser's field names so the app's existing parser
(`RadioStation.fromJson`, with its URL validation) reads it unchanged.

Where logos come from, in order:
  1. stations/custom_logos/<id>.png (added by hand);
  2. the station's `favicon` in Radio Browser;
  3. the station's own homepage: apple-touch-icon / icon link / og:image,
     then /favicon.ico. Skipped when the homepage host is shared by several
     stations (a hosting/portal page, whose logo would be the wrong one).
Stations with no usable logo are listed in stations/logos_missing.json and
get the app's coloured initials.
"""
import argparse
import hashlib
import io
import ipaddress
import json
import math
import os
import shutil
import socket
import ssl
import sys
import time
import unicodedata
import urllib.parse
import urllib.request
import warnings
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STATIONS = ROOT / "stations"
OVERRIDES = STATIONS / "overrides.json"
VERIFIED = STATIONS / "verified.json"
LOGOS = STATIONS / "logos"
CUSTOM_LOGOS = STATIONS / "custom_logos"
LISTS = STATIONS / "lists"
MISSING = STATIONS / "logos_missing.json"
DEFAULT_BASE_URL = "https://nice-radio-stations.pages.dev"
MIRRORS = ["de1.api.radio-browser.info", "de2.api.radio-browser.info", "at1.api.radio-browser.info"]
UA = "NiceRadio-StationBuilder/1.0"
SIZE = 160  # px, longest side: covers the 72dp home card at ~2x
MIN_SIDE = 48  # smaller images are blurry placeholders, not logos
MAX_PIXELS = 4096 * 4096  # bigger is no logo; refusing it stops decompression bombs
MIN_KEEP = 0.5  # a fresh list below half the published one is treated as a bad fetch
MANUAL_PREFIX = "manual-"
# Fields the app reads (`RadioStation.fromJson`); order is Radio Browser's votes ranking,
# which the app's dedupe relies on ("keep the first = most voted").
FIELDS = ("stationuuid", "name", "url", "url_resolved", "favicon", "tags", "state", "bitrate")
# Same names and UFs as lib/utils/places.dart.
STATES = {
    "Acre": "AC", "Alagoas": "AL", "Amapá": "AP", "Amazonas": "AM", "Bahia": "BA", "Ceará": "CE",
    "Distrito Federal": "DF", "Espírito Santo": "ES", "Goiás": "GO", "Maranhão": "MA",
    "Mato Grosso": "MT", "Mato Grosso do Sul": "MS", "Minas Gerais": "MG", "Pará": "PA",
    "Paraíba": "PB", "Paraná": "PR", "Pernambuco": "PE", "Piauí": "PI", "Rio de Janeiro": "RJ",
    "Rio Grande do Norte": "RN", "Rio Grande do Sul": "RS", "Rondônia": "RO", "Roraima": "RR",
    "Santa Catarina": "SC", "São Paulo": "SP", "Sergipe": "SE", "Tocantins": "TO",
}
# Countries other than Brazil, one country-wide list each. ISO code -> name.
# Same codes as lib/utils/places.dart. Careful when adding one: Spain (ES) and Peru (PE)
# are also Brazilian UFs and would overwrite those files.
COUNTRIES = {
    "AR": "Argentina", "BO": "Bolivia", "CL": "Chile", "EC": "Ecuador", "US": "United States",
    "MX": "Mexico", "PT": "Portugal", "GB": "United Kingdom", "UY": "Uruguay", "VE": "Venezuela",
}
# Region names as Radio Browser labels them -> ISO 3166-2 code. Same codes as lib/utils/places.dart.
# Outside the US and Mexico most stations carry no label, hence [region_of]'s other clues; the ones
# with no clue at all are only in the country-wide list, which the app never sees.
REGIONS = {
    "US": {
        "Alabama": "AL", "Alaska": "AK", "Arizona": "AZ", "Arkansas": "AR", "California": "CA",
        "Colorado": "CO", "Connecticut": "CT", "Delaware": "DE", "District of Columbia": "DC",
        "Florida": "FL", "Georgia": "GA", "Hawaii": "HI", "Idaho": "ID", "Illinois": "IL",
        "Indiana": "IN", "Iowa": "IA", "Kansas": "KS", "Kentucky": "KY", "Louisiana": "LA",
        "Maine": "ME", "Maryland": "MD", "Massachusetts": "MA", "Michigan": "MI", "Minnesota": "MN",
        "Mississippi": "MS", "Missouri": "MO", "Montana": "MT", "Nebraska": "NE", "Nevada": "NV",
        "New Hampshire": "NH", "New Jersey": "NJ", "New Mexico": "NM", "New York": "NY",
        "North Carolina": "NC", "North Dakota": "ND", "Ohio": "OH", "Oklahoma": "OK", "Oregon": "OR",
        "Pennsylvania": "PA", "Rhode Island": "RI", "South Carolina": "SC", "South Dakota": "SD",
        "Tennessee": "TN", "Texas": "TX", "Utah": "UT", "Vermont": "VT", "Virginia": "VA",
        "Washington": "WA", "West Virginia": "WV", "Wisconsin": "WI", "Wyoming": "WY",
    },
    # Radio Browser's official names.
    "MX": {
        "Aguascalientes": "AGU", "Baja California": "BCN", "Baja California Sur": "BCS",
        "Campeche": "CAM", "Chiapas": "CHP", "Chihuahua": "CHH", "Ciudad de México": "CMX",
        "Coahuila de Zaragoza": "COA", "Colima": "COL", "Durango": "DUR", "Guanajuato": "GUA",
        "Guerrero": "GRO", "Hidalgo": "HID", "Jalisco": "JAL", "México": "MEX",
        "Michoacán de Ocampo": "MIC", "Morelos": "MOR", "Nayarit": "NAY", "Nuevo León": "NLE",
        "Oaxaca": "OAX", "Puebla": "PUE", "Querétaro": "QUE", "Quintana Roo": "ROO",
        "San Luis Potosí": "SLP", "Sinaloa": "SIN", "Sonora": "SON", "Tabasco": "TAB",
        "Tamaulipas": "TAM", "Tlaxcala": "TLA", "Veracruz de Ignacio de la Llave": "VER",
        "Yucatán": "YUC", "Zacatecas": "ZAC",
    },
    "AR": {
        "Salta": "A", "Buenos Aires": "B", "Ciudad Autónoma de Buenos Aires": "C", "San Luis": "D",
        "Entre Ríos": "E", "La Rioja": "F", "Santiago del Estero": "G", "Chaco": "H",
        "San Juan": "J", "Catamarca": "K", "La Pampa": "L", "Mendoza": "M", "Misiones": "N",
        "Formosa": "P", "Neuquén": "Q", "Río Negro": "R", "Santa Fe": "S", "Tucumán": "T",
        "Chubut": "U", "Tierra del Fuego": "V", "Corrientes": "W", "Córdoba": "X", "Jujuy": "Y",
        "Santa Cruz": "Z",
    },
    "BO": {
        "El Beni": "B", "Cochabamba": "C", "Chuquisaca": "H", "La Paz": "L", "Pando": "N",
        "Oruro": "O", "Potosí": "P", "Santa Cruz": "S", "Tarija": "T",
    },
    "CL": {
        "Aisén del General Carlos Ibañez del Campo": "AI", "Antofagasta": "AN",
        "Arica y Parinacota": "AP", "La Araucanía": "AR", "Atacama": "AT", "Biobío": "BI",
        "Coquimbo": "CO", "Libertador General Bernardo O'Higgins": "LI", "Los Lagos": "LL",
        "Los Ríos": "LR", "Magallanes": "MA", "Maule": "ML", "Ñuble": "NB",
        "Región Metropolitana de Santiago": "RM", "Tarapacá": "TA", "Valparaíso": "VS",
    },
    "EC": {
        "Azuay": "A", "Bolívar": "B", "Carchi": "C", "Orellana": "D", "Esmeraldas": "E",
        "Cañar": "F", "Guayas": "G", "Chimborazo": "H", "Imbabura": "I", "Loja": "L", "Manabí": "M",
        "Napo": "N", "El Oro": "O", "Pichincha": "P", "Los Ríos": "R", "Morona Santiago": "S",
        "Santo Domingo de los Tsáchilas": "SD", "Santa Elena": "SE", "Tungurahua": "T",
        "Sucumbíos": "U", "Galápagos": "W", "Cotopaxi": "X", "Pastaza": "Y",
        "Zamora Chinchipe": "Z",
    },
    "PT": {
        "Aveiro": "01", "Beja": "02", "Braga": "03", "Bragança": "04", "Castelo Branco": "05",
        "Coimbra": "06", "Évora": "07", "Faro": "08", "Guarda": "09", "Leiria": "10",
        "Lisboa": "11", "Portalegre": "12", "Porto": "13", "Santarém": "14", "Setúbal": "15",
        "Viana do Castelo": "16", "Vila Real": "17", "Viseu": "18",
        "Região Autónoma dos Açores": "20", "Região Autónoma da Madeira": "30",
    },
    "GB": {
        "England": "ENG", "Scotland": "SCT", "Wales": "WLS", "Northern Ireland": "NIR",
    },
    "UY": {
        "Artigas": "AR", "Canelones": "CA", "Cerro Largo": "CL", "Colonia": "CO", "Durazno": "DU",
        "Florida": "FD", "Flores": "FS", "Lavalleja": "LA", "Maldonado": "MA", "Montevideo": "MO",
        "Paysandú": "PA", "Río Negro": "RN", "Rocha": "RO", "Rivera": "RV", "Salto": "SA",
        "San José": "SJ", "Soriano": "SO", "Tacuarembó": "TA", "Treinta y Tres": "TT",
    },
    "VE": {
        "Distrito Capital": "A", "Anzoátegui": "B", "Apure": "C", "Aragua": "D", "Barinas": "E",
        "Bolívar": "F", "Carabobo": "G", "Cojedes": "H", "Falcón": "I", "Guárico": "J", "Lara": "K",
        "Mérida": "L", "Miranda": "M", "Monagas": "N", "Nueva Esparta": "O", "Portuguesa": "P",
        "Sucre": "R", "Táchira": "S", "Trujillo": "T", "Yaracuy": "U", "Zulia": "V",
        "La Guaira": "X", "Delta Amacuro": "Y", "Amazonas": "Z",
    },
}
# Radio Browser labels UK stations by county or council area. Welsh ones carry a "[... GB-XXX]"
# suffix; these are the Scottish and Northern Irish ones, and anything else is England.
UK_AREAS = {
    "SCT": """aberdeen|aberdeenshire|angus|argyll and bute|clackmannanshire|dumfries and galloway|dundee|
        ayrshire|dunbartonshire|lothian|midlothian|edinburgh|eilean siar|falkirk|fife|glasgow|highland|
        inverclyde|moray|lanarkshire|orkney|perth and kinross|renfrewshire|scottish borders|shetland|stirling""",
    "NIR": "antrim|armagh|belfast|causeway|derry|fermanagh|lisburn|mid ulster|newry|ards and north down",
}
# City -> region, for stations without a label. From GeoNames (geonames.org, CC BY 4.0), cities over
# 15,000 people: [name, latitude, longitude, region code].
CITIES = json.loads((ROOT / "tool" / "cities.json").read_text(encoding="utf-8"))
MAX_COUNTRY = 150  # stations in a country-wide list: small download, still scrollable
MAX_REGION = 50
MAX_ICONS = 5  # tried per homepage: each may take the full download time, and a page can list thousands
APP_ICON = ROOT / "assets" / "icon" / "icon.png"
# The data is for the app, not for search engines.
ROBOTS = "User-agent: *\nDisallow: /\n"
HEADERS = """\
/v1/*
  Access-Control-Allow-Origin: *
/v1/*.json
  Cache-Control: public, max-age=3600
/v1/logos/*
  Cache-Control: public, max-age=31536000, immutable
"""


# What `add` entries name in 'state' -> list file: Brazilian states by name, the rest by code.
LIST_CODES = {**STATES, **{c: c for c in COUNTRIES},
              **{f"{c}-{r}": f"{c}-{r}" for c, regions in REGIONS.items() for r in regions.values()}}


def is_http(url):
    return isinstance(url, str) and url.lower().startswith(("http://", "https://"))


# ------------------------------------------------------------------ overrides

def validate_overrides(o):
    """Problems with the hand-edited overrides file, as readable strings."""
    errors = []
    allowed = {"hide", "rename", "stream", "add"}
    if not isinstance(o, dict):
        return ["the file must be a JSON object"]
    errors += [f"unknown key '{k}' (use {sorted(allowed)})" for k in o if k not in allowed]
    if not isinstance(o.get("hide", []), list) or not all(isinstance(i, str) for i in o.get("hide", [])):
        errors.append("'hide' must be a list of station ids")
    for key in ("rename", "stream"):
        value = o.get(key, {})
        if not isinstance(value, dict) or not all(isinstance(v, str) and v.strip() for v in value.values()):
            errors.append(f"'{key}' must map station ids to non-empty text")
    stream = o.get("stream", {})
    errors += [f"stream for {i} is not an http(s) URL: {u}" for i, u in (stream if isinstance(stream, dict) else {}).items()
               if isinstance(u, str) and not is_http(u)]
    added = o.get("add", [])
    if not isinstance(added, list):
        return errors + ["'add' must be a list"]
    seen = set()
    for n, entry in enumerate(added):
        where = f"add[{n}]"
        if not isinstance(entry, dict):
            errors.append(f"{where} must be an object")
            continue
        sid = entry.get("id", "")
        if not isinstance(sid, str) or not sid.startswith(MANUAL_PREFIX) or len(sid) <= len(MANUAL_PREFIX):
            errors.append(f"{where}: 'id' must start with '{MANUAL_PREFIX}' (e.g. manual-sp-radio-x)")
        elif sid in seen:
            errors.append(f"{where}: id '{sid}' is repeated")
        seen.add(sid)
        if entry.get("state") not in LIST_CODES:
            errors.append(f"{where}: 'state' must be a Brazilian state name ('São Paulo') "
                          "or a list code of another country ('UY', 'US-CA')")
        if not isinstance(entry.get("name"), str) or not entry["name"].strip():
            errors.append(f"{where}: 'name' is required")
        if not is_http(entry.get("stream")):
            errors.append(f"{where}: 'stream' must be an http(s) URL")
        for opt in ("favicon", "homepage"):
            if opt in entry and not is_http(entry[opt]):
                errors.append(f"{where}: '{opt}' must be an http(s) URL")
    return errors


def validate_verified(verified):
    """Problems with stations/verified.json: {id: {"region": list code of a state abroad, "logo": false, ...}}."""
    if not isinstance(verified, dict) or not all(isinstance(v, dict) for v in verified.values()):
        return ["it must map station ids to objects"]
    codes = {c for c in LIST_CODES.values() if "-" in c}
    errors = [f"{i}: 'region' must be a state code like 'UY-MO', not {v['region']!r}"
              for i, v in verified.items() if "region" in v and v["region"] not in codes]
    return errors + [f"{i}: 'logo' can only be false (drops a wrong logo)"
                     for i, v in verified.items() if v.get("logo", False) is not False]


def apply_overrides(state, stations, o):
    """One state's station list with the overrides applied (input untouched)."""
    hide = set(o.get("hide", []))
    out = []
    for s in stations:
        sid = s["stationuuid"]
        if sid in hide or sid.startswith(MANUAL_PREFIX):  # manual ones are re-added below
            continue
        s = dict(s)
        if sid in o.get("rename", {}):
            s["name"] = o["rename"][sid]
        if sid in o.get("stream", {}):
            s["url"] = s["url_resolved"] = o["stream"][sid]
        out.append(s)
    for e in o.get("add", []):
        if e["state"] == state and e["id"] not in hide:
            out.append({"stationuuid": e["id"], "name": e["name"].strip(), "url": e["stream"],
                        "url_resolved": e["stream"], "favicon": e.get("favicon", ""),
                        "homepage": e.get("homepage", ""), "tags": e.get("tags", ""),
                        "state": state, "bitrate": e.get("bitrate", 0)})
    return out


def unknown_ids(o, known):
    ids = set(o.get("hide", [])) | set(o.get("rename", {})) | set(o.get("stream", {}))
    return sorted(i for i in ids if i not in known and not i.startswith(MANUAL_PREFIX))


def _words(text):
    plain = unicodedata.normalize("NFKD", text or "").encode("ascii", "ignore").decode().lower()
    return " " + " ".join("".join(c if c.isalnum() else " " for c in plain).split()) + " "


def state_of(label):
    """The state a free-text Radio Browser label names ("Curitiba Paraná" -> Paraná), longest
    name winning ("Mato Grosso do Sul" over "Mato Grosso"), or None when it names none."""
    found = [name for name in STATES if _words(name) in _words(label)]
    return max(found, key=len) if found else None


def keep_in_state(stations, state):
    """Drops stations that belong to another state. Radio Browser's `state` search matches any
    substring, so "Pará" also returns Paraná and Paraíba, "Mato Grosso" Mato Grosso do Sul."""
    return [s for s in stations if state_of(s.get("state")) in (None, state)]


# Words that say nothing about which station it is.
GENERIC = set("radio fm am mhz khz web brasil brazil rio sao santa nova novo de da do das dos e "
              "the aac mp3 hd live ao vivo".split()) | {uf.lower() for uf in STATES.values()}
# The same for the other countries. Kept apart so Brazil's lists don't change.
GENERIC_ABROAD = GENERIC | set(
    "la el los las del y en san vivo online estacion emisora stereo of and in new city station music "
    "argentina buenos aires bolivia chile santiago ecuador quito guayaquil mexico portugal lisboa porto "
    "uk london uruguay montevideo venezuela caracas usa".split()) | {
    code.lower() for regions in REGIONS.values() for code in regions.values()}


def _fm_frequency(name):
    """97.5 from "Melodia FM 97,5" (FM band only), else None."""
    words = _words(name).split()
    for a, b in zip(words, words[1:]):
        if a.isdigit() and b.isdigit() and len(b) == 1 and 87 <= int(a) <= 108:
            return f"{a}.{b}"
    return None


def dedupe_by_frequency(stations, abroad=False):
    """Drops a station when an earlier (more voted) one in the same state has the same FM frequency
    and shares a meaningful name word: "Melodia FM 97.5" and "Rádio Melodia 97.5 FM" are one station,
    while "Rádio Seabra FM 104.9" and "Rádio Novo Amanhecer 104.9 FM" (two cities) stay apart.

    [abroad] compares only the text before " - ": Mexican names end in the owner ("La Mejor
    Cuernavaca - 97.3 FM - XHVZ-FM - MVS Radio"), which merged unrelated cities."""
    kept, seen = [], {}
    for s in stations:
        freq = _fm_frequency(s.get("name"))
        name = (s.get("name") or "").split(" - ")[0] if abroad else s.get("name")
        words = {w for w in _words(name).split() if not w.isdigit() and w not in (GENERIC_ABROAD if abroad else GENERIC)}
        if freq and any(words & other for other in seen.get(freq, [])):
            continue
        if freq:
            seen.setdefault(freq, []).append(words)
        kept.append(s)
    return kept


def _city_regions(code):
    """Normalized city name -> region. A name found in two regions says nothing, so it is left out."""
    found = {}
    for name, _, _, region in CITIES.get(code, []):
        found.setdefault(_words(name), set()).add(region)
    return {name: regions.pop() for name, regions in found.items() if len(regions) == 1 and len(name) > 6}


def _uk_nation(label):
    if "[" in label or _words("wales") in _words(label):
        return "WLS"
    if _words("northern ireland") in _words(label):
        return "NIR"
    for nation, areas in UK_AREAS.items():
        if any(_words(area) in _words(label) for area in areas.split("|")):
            return nation
    return "SCT" if _words("scotland") in _words(label) else "ENG"


def region_finder(code, stations, verified={}):
    """A function giving a station's region code (or None): checked by hand
    ([verified]), else from its label, else from the one city its name mentions, else from the city nearest to its coordinates.

    Coordinates shared by 3+ stations are ignored: they are the middle of the country, typed in by
    people who didn't know the place (316 Venezuelan stations sit on one spot of the Amazon)."""
    labels = {_words(name): r for name, r in REGIONS[code].items()}
    cities = _city_regions(code)
    spots = Counter((s.get("geo_lat"), s.get("geo_long")) for s in stations)

    def find(s):
        checked = verified.get(s.get("stationuuid"), {}).get("region", "")
        if checked.startswith(f"{code}-"):
            return checked.partition("-")[2]
        label = (s.get("state") or "").strip()
        if label:
            return _uk_nation(label) if code == "GB" else labels.get(_words(label))
        name = _words(s.get("name"))
        named = {region for city, region in cities.items() if city in name}
        if len(named) == 1:
            return named.pop()
        lat, lon = s.get("geo_lat"), s.get("geo_long")
        if lat is None or lon is None or spots[lat, lon] > 2 or not CITIES.get(code):
            return None
        shrink = math.cos(math.radians(lat))  # a degree of longitude is shorter away from the equator
        distance, region = min((math.hypot(la - lat, (lo - lon) * shrink), r) for _, la, lo, r in CITIES[code])
        return region if distance < 1 else None  # ~110 km: farther than that it is not in the country

    return find


def split_country(code, stations, verified={}):
    """{list code: stations} for a country: its country-wide list (most voted first) and one per
    region. A station whose region is known can be in both."""
    lists = {code: [], **{f"{code}-{r}": [] for r in REGIONS[code].values()}}
    find = region_finder(code, stations, verified)
    for s in stations:
        lists[code].append(s)
        region = find(s)
        if region:
            s["region"] = f"{code}-{region}"  # kept in stations/lists/<country>.json: shows who still lacks one
            lists[s["region"]].append(s)
    lists = {k: dedupe_by_frequency(v, abroad=True) for k, v in lists.items()}
    lists[code] = lists[code][:MAX_COUNTRY]
    # A national network counts for its headquarters' state: the country's favorites stay even past
    # the state's limit, or England would lose half of them.
    top = {s["stationuuid"] for s in lists[code]}
    return {k: v if k == code else [s for n, s in enumerate(v) if n < MAX_REGION or s["stationuuid"] in top]
            for k, v in lists.items()}


def choose_base(fresh, published, min_keep=MIN_KEEP):
    """Fresh Radio Browser list, or the published one when the fetch failed or shrank a lot."""
    published = [s for s in published if not s["stationuuid"].startswith(MANUAL_PREFIX)]
    if fresh is None or len(fresh) < min_keep * len(published):
        return published, False
    return fresh, True


# ---------------------------------------------------------------- network

def _ssl_context():
    # python.org builds on macOS ship no root certificates; fall back to certifi or the system bundle.
    try:
        import certifi
        return ssl.create_default_context(cafile=certifi.where())
    except ImportError:
        system = Path("/etc/ssl/cert.pem")
        return ssl.create_default_context(cafile=str(system) if system.exists() else None)


CTX = _ssl_context()


def _check_public(url):
    """Refuses URLs whose host resolves to a private/loopback/link-local address: logo and
    homepage URLs come from crowdsourced data, and the runner must not fetch its own network."""
    host = urllib.parse.urlparse(url).hostname
    if not host:
        raise ValueError(f"no host in {url}")
    for info in socket.getaddrinfo(host, None):
        if not ipaddress.ip_address(info[4][0].split("%")[0]).is_global:
            raise ValueError(f"non-public address for {host}")


class _PublicRedirects(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        _check_public(newurl)  # every hop, not just the first URL
        return super().redirect_request(req, fp, code, msg, headers, newurl)


_OPENER = urllib.request.build_opener(urllib.request.HTTPSHandler(context=CTX), _PublicRedirects)


def get(url, limit=3_000_000, timeout=8):
    # shortcut: the address is checked, then resolved again by urllib (DNS rebinding window);
    # fine for a throwaway CI runner, pin the IP if this ever runs somewhere with secrets nearby.
    _check_public(url)
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with _OPENER.open(req, timeout=timeout) as r:
        return _read(r, limit, timeout * 4), r.headers.get("content-type", "")


def _read(response, limit, seconds):
    """Up to [limit] bytes within [seconds] in total. The socket timeout only covers each read: a
    "logo" that is really a live stream, or a trickling server, would hold the build for good."""
    deadline = time.monotonic() + seconds
    data = b""
    while len(data) < limit and (chunk := response.read1(min(65536, limit - len(data)))):
        data += chunk
        if time.monotonic() > deadline:
            raise TimeoutError("too slow")
    return data


def _search(label, max_bytes, **query):
    """Radio Browser's working stations matching [query], most voted first; None when every mirror failed."""
    qs = urllib.parse.urlencode({**query, "order": "votes", "reverse": "true", "hidebroken": "true"})
    for host in MIRRORS:
        try:
            data, _ = get(f"https://{host}/json/stations/search?{qs}", limit=max_bytes, timeout=30)
            return [s for s in json.loads(data) if s.get("stationuuid")]
        except Exception:
            continue
    print(f"::warning::could not list {label}; keeping its published stations", file=sys.stderr)
    return None


def fetch_state(name):
    found = _search(name, 20_000_000, country="Brazil", state=name, limit=100)
    return None if found is None else keep_in_state(found, name)


def fetch_country(code, verified):
    # The whole country in one request (the US is ~15 MB): cheaper than one per region.
    found = _search(COUNTRIES[code], 60_000_000, countrycode=code, limit=30000)
    return None if found is None else split_country(code, found, verified)


def to_png(raw):
    """Raw image bytes -> small PNG bytes, or None when unusable."""
    from PIL import Image  # only the logo step needs Pillow (tests don't)
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error", Image.DecompressionBombWarning)
            img = Image.open(io.BytesIO(raw))
            # The size comes from the header, before decoding: refuse decompression bombs.
            if min(img.size) < MIN_SIDE or img.size[0] * img.size[1] > MAX_PIXELS:
                return None
            img.draft("RGB", (SIZE, SIZE))  # JPEG: decode straight at a reduced scale
            img = img.convert("RGBA")
            img.thumbnail((SIZE, SIZE), Image.LANCZOS)
            # 256 colours: about a third of the bytes, no visible difference at this size.
            img = img.quantize(256, method=Image.Quantize.FASTOCTREE)
        out = io.BytesIO()
        img.save(out, "PNG", optimize=True)
        return out.getvalue()
    except Exception:
        return None


def try_url(url):
    if not is_http(url):
        return None
    try:
        raw, _ = get(url)
    except Exception:
        return None
    return to_png(raw)


class IconLinks(HTMLParser):
    def __init__(self):
        super().__init__()
        self.found = []  # (priority, href)

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "link" and a.get("href"):
            rel = (a.get("rel") or "").lower()
            if "apple-touch-icon" in rel:
                self.found.append((0, a["href"]))
            elif "icon" in rel:
                self.found.append((2, a["href"]))
        elif tag == "meta" and (a.get("property") or "").lower() == "og:image" and a.get("content"):
            self.found.append((1, a["content"]))


def from_homepage(homepage):
    candidates = []
    try:
        raw, _ = get(homepage, limit=400_000)
        parser = IconLinks()
        parser.feed(raw.decode("utf-8", "ignore"))
        candidates = [urllib.parse.urljoin(homepage, h) for _, h in sorted(parser.found)[:MAX_ICONS]]
    except Exception:
        pass
    candidates.append(urllib.parse.urljoin(homepage, "/favicon.ico"))
    for url in candidates:
        png = try_url(url)
        if png:
            return png
    return None


# ------------------------------------------------------------------ logos

def _host(url):
    return urllib.parse.urlparse(url or "").netloc.lower().removeprefix("www.")


def update_logos(stations, complete, retry, wrong=()):
    """Fills stations/logos/ for [stations]; returns the set of ids without a logo. The ones in
    [wrong] publish some other brand's logo: they get none (the app shows initials)."""
    LOGOS.mkdir(parents=True, exist_ok=True)
    hosts = Counter(h for h in (_host(s.get("homepage")) for s in stations) if h)
    known_missing = set() if retry or not MISSING.exists() else set(json.loads(MISSING.read_text(encoding="utf-8")))

    def work(s):
        uid = s["stationuuid"]
        if (CUSTOM_LOGOS / f"{uid}.png").exists():
            return uid, "custom"
        dest = LOGOS / f"{uid}.png"
        if uid in wrong:
            dest.unlink(missing_ok=True)
            return uid, "miss"
        if dest.exists():
            return uid, "have"
        if uid in known_missing:
            return uid, "miss"
        png = try_url(s.get("favicon"))
        source = "favicon"
        if png is None:
            home = (s.get("homepage") or "").strip()
            if is_http(home) and hosts[_host(home)] <= 2:
                png, source = from_homepage(home), "homepage"
        if png is None:
            return uid, "miss"
        dest.write_bytes(png)
        return uid, source

    stats = Counter()
    missing = set()
    with ThreadPoolExecutor(32) as ex:
        for uid, status in ex.map(work, stations):
            stats[status] += 1
            if status == "miss":
                missing.add(uid)
    # The same image on 3+ stations is a generic/portal logo, not theirs: drop it.
    by_hash = {}
    for f in LOGOS.glob("*.png"):
        by_hash.setdefault(hashlib.md5(f.read_bytes()).hexdigest(), []).append(f)
    for files in by_hash.values():
        if len(files) > 2:
            for f in files:
                f.unlink()
                missing.add(f.stem)
    # Drop logos of stations no longer listed. Only after a complete listing:
    # a partial one must not delete good files.
    listed = {s["stationuuid"] for s in stations}
    for f in LOGOS.glob("*.png") if complete else []:
        if f.stem not in listed:
            f.unlink()
    MISSING.write_text(json.dumps(sorted(missing & listed), indent=0) + "\n", encoding="utf-8")
    print(f"logos: {dict(stats)}")
    return missing


def logo_file(uid):
    custom = CUSTOM_LOGOS / f"{uid}.png"
    if custom.exists():
        return custom
    fetched = LOGOS / f"{uid}.png"
    return fetched if fetched.exists() else None


def hashed_name(uid, path):
    # Content hash in the name: a changed logo gets a new URL, so the app's
    # per-URL disk cache and the CDN's immutable cache both stay correct.
    return f"{uid}-{hashlib.sha256(path.read_bytes()).hexdigest()[:10]}.png"


def write_favicon(dest):
    """The app icon as a multi-size favicon.ico (browsers ask for it when someone opens a list)."""
    from PIL import Image
    Image.open(APP_ICON).convert("RGBA").save(dest, sizes=[(16, 16), (32, 32), (48, 48)])


# ------------------------------------------------------------------- main

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--retry", action="store_true", help="retry stations recorded as missing a logo")
    ap.add_argument("--site", type=Path, help="also assemble the deployable folder here")
    ap.add_argument("--base-url", default=os.environ.get("STATIONS_BASE_URL", DEFAULT_BASE_URL))
    args = ap.parse_args()
    base_url = args.base_url.rstrip("/")

    overrides = json.loads(OVERRIDES.read_text(encoding="utf-8")) if OVERRIDES.exists() else {}
    errors = validate_overrides(overrides)
    if errors:
        sys.exit("stations/overrides.json is invalid:\n  - " + "\n  - ".join(errors))
    verified = json.loads(VERIFIED.read_text(encoding="utf-8")) if VERIFIED.exists() else {}
    errors = validate_verified(verified)
    if errors:
        sys.exit("stations/verified.json is invalid:\n  - " + "\n  - ".join(errors))

    with ThreadPoolExecutor(6) as ex:
        fresh = dict(zip(STATES, ex.map(fetch_state, STATES)))
        fresh = {k: v if v is None else dedupe_by_frequency(v) for k, v in fresh.items()}
        for code, found in zip(COUNTRIES, ex.map(lambda c: fetch_country(c, verified), COUNTRIES)):
            fresh.update({k: None for k in LIST_CODES if k.split("-")[0] == code} if found is None else found)

    lists = {}
    complete = True
    kept = set()  # countries whose published lists stay, regions included
    for state, code in LIST_CODES.items():
        path = LISTS / f"{code}.json"
        published = json.loads(path.read_text(encoding="utf-8")) if path.exists() else []
        country, _, region = code.partition("-")
        if region:
            # The country's verdict: a region with 2 stations "halves" when one of them leaves.
            base, ok = choose_base(None if country in kept else fresh[state], published, min_keep=0)
        else:
            base, ok = choose_base(fresh[state], published)
        if not ok and not region:
            kept.add(code)
            if fresh[state] is not None:
                print(f"::warning::{state}: Radio Browser returned {len(fresh[state])} stations, "
                      f"published has {len(published)}; keeping the published ones")
        complete &= ok
        lists[state] = apply_overrides(state, base, overrides)

    # By id: a US/Mexican station is in its region's list and maybe in the country's too.
    every = list({s["stationuuid"]: s for stations in lists.values() for s in stations}.values())
    if not every:
        sys.exit("no stations at all (offline?); nothing changed")
    for sid in unknown_ids(overrides, {s["stationuuid"] for s in every}
                           | {s["stationuuid"] for stations in fresh.values() for s in stations or []}):
        print(f"::warning::overrides.json mentions {sid}, which no longer exists in Radio Browser")

    update_logos(every, complete, args.retry, {i for i, v in verified.items() if v.get("logo") is False})

    LISTS.mkdir(parents=True, exist_ok=True)
    site_logos = None
    if args.site:
        shutil.rmtree(args.site, ignore_errors=True)
        site_logos = args.site / "v1" / "logos"
        site_logos.mkdir(parents=True)
        (args.site / "_headers").write_text(HEADERS, encoding="utf-8")
        (args.site / "robots.txt").write_text(ROBOTS, encoding="utf-8")
        write_favicon(args.site / "favicon.ico")
    for state, code in LIST_CODES.items():
        published = []
        for s in lists[state]:
            entry = {k: s.get(k, "") for k in FIELDS}
            region = code if "-" in code else s.get("region")
            if region:
                entry["region"] = region
            logo = logo_file(s["stationuuid"])
            entry["favicon"] = ""
            if logo:
                name = hashed_name(s["stationuuid"], logo)
                entry["favicon"] = f"{base_url}/v1/logos/{name}"
                if site_logos:
                    shutil.copyfile(logo, site_logos / name)
            published.append(entry)
        text = json.dumps(published, ensure_ascii=False, indent=1) + "\n"
        (LISTS / f"{code}.json").write_text(text, encoding="utf-8")
        # A country-wide list is only our worklist of stations still without a state: not published.
        if args.site and code not in COUNTRIES:
            (args.site / "v1" / f"{code}.json").write_text(text, encoding="utf-8")
    # How many stations each region has, so the app only offers the ones with something to play.
    counts = {c: {code: len(lists[code]) for code in LIST_CODES.values() if code.startswith(f"{c}-") and lists[code]}
              for c in COUNTRIES}
    text = json.dumps(counts, indent=1) + "\n"
    (LISTS / "regions.json").write_text(text, encoding="utf-8")
    if args.site:
        (args.site / "v1" / "regions.json").write_text(text, encoding="utf-8")
    print(f"{len(every)} stations in {len(lists)} lists")


if __name__ == "__main__":
    main()
