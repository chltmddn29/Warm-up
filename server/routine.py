"""동작 데이터 로드와 루틴 조합 로직 (FastAPI와 분리된 순수 함수)."""

import json
from functools import lru_cache
from pathlib import Path

DATA_PATH = Path(__file__).parent / "data" / "exercises.json"

# 응답에 내보내는 동작 필드 (uses는 건너뛰기 계산용 내부 필드)
STEP_FIELDS = ("id", "name", "seconds", "description", "caution", "type", "area", "source")


class UnknownAreaError(ValueError):
    def __init__(self, area_ids: list[str]):
        self.area_ids = area_ids
        super().__init__(f"알 수 없는 부위: {', '.join(area_ids)}")


@lru_cache
def load_data() -> dict:
    with DATA_PATH.open(encoding="utf-8") as f:
        return json.load(f)


def area_ids() -> list[str]:
    return [a["id"] for a in load_data()["areas"]]


def parse_area_list(raw: str | None) -> list[str]:
    """'ankle, knee,,ankle' -> ['ankle', 'knee'] (공백·빈 값·중복 제거, 순서 유지)."""
    if not raw:
        return []
    result: list[str] = []
    for part in raw.split(","):
        part = part.strip()
        if part and part not in result:
            result.append(part)
    return result


def build_routine(stiff: list[str], pain: list[str]) -> dict:
    data = load_data()
    rules = data["rules"]
    valid = area_ids()

    unknown = [a for a in [*stiff, *pain] if a not in valid]
    if unknown:
        raise UnknownAreaError(list(dict.fromkeys(unknown)))

    pain_set = set(pain)
    # 같은 부위가 둘 다 있으면 pain 우선. 부위 순서는 /areas 순서를 따른다.
    stiff_areas = [a for a in valid if a in stiff and a not in pain_set]
    pain_areas = [a for a in valid if a in pain_set]

    def usable(step: dict) -> bool:
        return not pain_set.intersection(step["uses"])

    common = [s for s in data["steps"] if s["type"] == "common" and usable(s)]

    area_candidates = {
        area: [s for s in data["steps"] if s["type"] == "area" and s["area"] == area and usable(s)]
        for area in stiff_areas
    }

    # 부위당 보강 동작 2개를 넣되, 공통 동작을 최소 시간으로 줄여도 넘치면 1개로 줄인다.
    max_total = rules["max_total_seconds"]
    min_common = rules["min_common_seconds"] * len(common)
    per_area = rules["area_steps_per_stiff_area"]
    while per_area > 1:
        area_total = sum(s["seconds"] for c in area_candidates.values() for s in c[:per_area])
        if min_common + area_total <= max_total:
            break
        per_area -= 1
    area_steps = [s for c in area_candidates.values() for s in c[:per_area]]

    # 총 시간이 5~6분을 넘으면 공통 동작 시간을 비율대로 줄인다 (5초 단위, 최소 시간 보장).
    common_seconds = [s["seconds"] for s in common]
    area_total = sum(s["seconds"] for s in area_steps)
    if sum(common_seconds) + area_total > max_total and common_seconds:
        ratio = (max_total - area_total) / sum(common_seconds)
        common_seconds = [
            max(rules["min_common_seconds"], int(sec * ratio) // 5 * 5) for sec in common_seconds
        ]

    steps = [
        {**_public(s), "seconds": sec} for s, sec in zip(common, common_seconds, strict=True)
    ] + [_public(s) for s in area_steps]

    return {
        "total_seconds": sum(s["seconds"] for s in steps),
        "steps": steps,
        "notices": [{"area": a, "message": data["pain_notice"]} for a in pain_areas],
    }


def _public(step: dict) -> dict:
    return {k: step[k] for k in STEP_FIELDS}
