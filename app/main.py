"""Shortly: a deliberately small link shortener.

The app is not the point of this repo. It's the patient that every later
module (containers, CI/CD, Kubernetes, monitoring) gets to operate on.
"""

import secrets
import sqlite3
import string
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import RedirectResponse
from pydantic import BaseModel, HttpUrl

from app import db

ALPHABET = string.ascii_letters + string.digits
CODE_LENGTH = 6



class LinkIn(BaseModel):
    url: HttpUrl


class LinkOut(BaseModel):
    code: str
    url: str
    short_url: str
    hits: int


@asynccontextmanager
async def lifespan(_app: FastAPI):
    db.init_db()  # create the table on startup if it doesn't exist yet
    yield


app = FastAPI(title="Shortly", version="0.1.0", lifespan=lifespan)


def new_code() -> str:
    return "".join(secrets.choice(ALPHABET) for _ in range(CODE_LENGTH))


@app.get("/health")
def health() -> dict:
    """Is the process up and can it reach its database?"""
    try:
        db.ping()
    except sqlite3.Error as exc:
        raise HTTPException(status_code=503, detail=f"database unavailable: {exc}")
    return {"status": "ok"}


@app.post("/links", response_model=LinkOut, status_code=201)
def create_link(link: LinkIn, request: Request) -> LinkOut:
    url = str(link.url)
    # Retry on the (very unlikely) chance of a code collision.
    for _ in range(5):
        code = new_code()
        try:
            db.insert_link(code, url)
            break
        except sqlite3.IntegrityError:
            continue
    else:
        raise HTTPException(status_code=500, detail="could not generate a unique code")
    return LinkOut(code=code, url=url, short_url=f"{request.base_url}{code}", hits=0)


@app.get("/links/{code}", response_model=LinkOut)
def link_stats(code: str, request: Request) -> LinkOut:
    row = db.get_link(code)
    if row is None:
        raise HTTPException(status_code=404, detail="link not found")
    return LinkOut(
        code=row["code"],
        url=row["url"],
        short_url=f"{request.base_url}{row['code']}",
        hits=row["hits"],
    )


@app.get("/{code}")
def follow(code: str) -> RedirectResponse:
    row = db.get_link(code)
    if row is None:
        raise HTTPException(status_code=404, detail="link not found")
    db.record_hit(code)
    return RedirectResponse(row["url"], status_code=307)
