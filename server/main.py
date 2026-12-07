"""워밍업 API. 명세: 노션 '워밍업 프로젝트 > API 명세서'."""

from contextlib import asynccontextmanager
from datetime import datetime
from typing import Annotated

from fastapi import FastAPI, Header, HTTPException, Query
from pydantic import BaseModel, Field, field_validator

import db
from routine import UnknownAreaError, area_ids, build_routine, load_data, parse_area_list


@asynccontextmanager
async def lifespan(_: FastAPI):
    db.init_db()
    yield


app = FastAPI(title="워밍업 API", version="1.0.0", lifespan=lifespan)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/areas")
def areas():
    return {"areas": load_data()["areas"]}


@app.get("/routines")
def routines(
    stiff: Annotated[str | None, Query(description="뻐근한 부위, 쉼표로 구분")] = None,
    pain: Annotated[str | None, Query(description="통증 부위, 쉼표로 구분")] = None,
):
    try:
        return build_routine(parse_area_list(stiff), parse_area_list(pain))
    except UnknownAreaError as e:
        raise HTTPException(status_code=400, detail=str(e)) from e


class SessionIn(BaseModel):
    match_time: datetime | None = None
    stiff: list[str] = Field(default_factory=list)
    pain: list[str] = Field(default_factory=list)
    total_seconds: int = Field(ge=0, le=3600)
    completed_at: datetime

    @field_validator("stiff", "pain")
    @classmethod
    def check_areas(cls, v: list[str]) -> list[str]:
        unknown = [a for a in v if a not in area_ids()]
        if unknown:
            raise ValueError(f"알 수 없는 부위: {', '.join(unknown)}")
        return list(dict.fromkeys(v))


@app.post("/sessions", status_code=201)
def create_session(
    body: SessionIn,
    x_device_id: Annotated[str, Header(min_length=1, max_length=64)],
):
    session_id = db.insert_session(
        device_id=x_device_id,
        match_time=body.match_time,
        stiff=body.stiff,
        pain=body.pain,
        total_seconds=body.total_seconds,
        completed_at=body.completed_at,
    )
    return {"id": session_id}


@app.get("/sessions")
def list_sessions(
    x_device_id: Annotated[str, Header(min_length=1, max_length=64)],
    limit: Annotated[int, Query(ge=1, le=100)] = 30,
):
    """이 기기의 완료 기록 (최근 순)."""
    return {"sessions": db.list_sessions(x_device_id, limit)}
