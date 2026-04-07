"""Singapore geocoding helpers (postal code -> lat/lng).

Uses OneMap Common API search:
`https://developers.onemap.sg/commonapi/search`
"""

from __future__ import annotations

import json
import os
import urllib.parse
import urllib.request
from dataclasses import dataclass


@dataclass(frozen=True)
class LatLng:
    lat: float
    lng: float


class GeocodeError(RuntimeError):
    pass


def _geocode_disabled() -> bool:
    """
    Allow disabling geocoding in dev/offline environments.
    Set DISABLE_GEOCODE_SG=1/true/yes/on to skip OneMap calls.
    """
    v = (os.getenv("DISABLE_GEOCODE_SG") or "").strip().lower()
    return v in {"1", "true", "yes", "y", "on"}


def _onemap_search_url(search_val: str) -> str:
    base = "https://developers.onemap.sg/commonapi/search"
    qs = urllib.parse.urlencode(
        {
            "searchVal": search_val,
            "returnGeom": "Y",
            "getAddrDetails": "Y",
            "pageNum": 1,
        }
    )
    return f"{base}?{qs}"


def geocode_sg_postal_code(postal_code: str) -> LatLng:
    """Geocode a Singapore postal code (6 digits recommended)."""
    if _geocode_disabled():
        raise GeocodeError("Geocoding is disabled (DISABLE_GEOCODE_SG)")

    pc = (postal_code or "").strip()
    if not pc:
        raise GeocodeError("postal_code is empty")

    url = _onemap_search_url(pc)
    req = urllib.request.Request(url)
    token = (os.getenv("ONEMAP_TOKEN") or "").strip()
    if token:
        # If the API requires auth, allow supplying bearer token via env.
        req.add_header("Authorization", f"Bearer {token}")

    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            body = resp.read().decode("utf-8", errors="replace")
    except Exception as e:  # noqa: BLE001 - surface as GeocodeError
        raise GeocodeError(f"Failed to call OneMap search: {e}") from e

    try:
        payload = json.loads(body)
    except json.JSONDecodeError as e:
        raise GeocodeError("Invalid OneMap response JSON") from e

    results = payload.get("results") if isinstance(payload, dict) else None
    if not isinstance(results, list) or not results:
        raise GeocodeError("No results for postal_code")

    first = results[0]
    if not isinstance(first, dict):
        raise GeocodeError("Invalid OneMap result")

    lat_raw = first.get("LATITUDE") or first.get("latitude")
    lng_raw = first.get("LONGITUDE") or first.get("longitude")
    try:
        lat = float(str(lat_raw).strip())
        lng = float(str(lng_raw).strip())
    except Exception as e:  # noqa: BLE001
        raise GeocodeError("Missing/invalid lat/lng from OneMap") from e

    return LatLng(lat=lat, lng=lng)

