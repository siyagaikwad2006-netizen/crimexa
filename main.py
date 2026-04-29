"""
CRIMEXA FastAPI Backend
Run:  uvicorn app.main:app --reload
"""
# ── app/main.py ─────────────────────────────────────────────────────────────
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging, time

from app.config import settings
from app.database import init_firebase
from app.routes import auth, users, cases, evidence, ai, reports, reconstruction, dashboard

logging.basicConfig(level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s")
logger = logging.getLogger("crimexa")

app = FastAPI(
    title="CRIMEXA API",
    description="AI-Powered Crime Scene Investigation Backend",
    version="2.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# ── CORS ─────────────────────────────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Request timing middleware ─────────────────────────────────────────────────
@app.middleware("http")
async def add_process_time(request: Request, call_next):
    start = time.time()
    response = await call_next(request)
    response.headers["X-Process-Time"] = f"{(time.time()-start)*1000:.1f}ms"
    return response

# ── Global exception handler ──────────────────────────────────────────────────
@app.exception_handler(Exception)
async def global_handler(request: Request, exc: Exception):
    logger.error(f"Unhandled: {exc}", exc_info=True)
    return JSONResponse(status_code=500,
        content={"success": False, "message": "Internal server error"})

# ── Startup ───────────────────────────────────────────────────────────────────
@app.on_event("startup")
async def startup():
    logger.info("Starting CRIMEXA API...")
    init_firebase()
    logger.info("Firebase initialised")

# ── Routers ───────────────────────────────────────────────────────────────────
PREFIX = "/api"
app.include_router(auth.router,           prefix=f"{PREFIX}/auth",           tags=["Auth"])
app.include_router(users.router,          prefix=f"{PREFIX}/users",          tags=["Users"])
app.include_router(cases.router,          prefix=f"{PREFIX}/cases",          tags=["Cases"])
app.include_router(evidence.router,       prefix=f"{PREFIX}/evidence",       tags=["Evidence"])
app.include_router(ai.router,             prefix=f"{PREFIX}/ai",             tags=["AI"])
app.include_router(reports.router,        prefix=f"{PREFIX}/reports",        tags=["Reports"])
app.include_router(reconstruction.router, prefix=f"{PREFIX}/reconstruction", tags=["Reconstruction"])
app.include_router(dashboard.router,      prefix=f"{PREFIX}/dashboard",      tags=["Dashboard"])

@app.get("/health")
async def health():
    return {"status": "ok", "version": "2.1.0", "service": "CRIMEXA API"}
