from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routers import ussd
from app.database import engine
from app.models import Base

app = FastAPI(title="SoilSync AI Backend", version="0.1.0")

# Allow CORS for local development (React Native / Web Dashboard)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include the USSD router
app.include_router(ussd.router, tags=["USSD"])

@app.on_event("startup")
async def startup():
    # Note: We use the tables we already created via SQL in Step 3.
    # This is just a safety check to ensure models are mapped.
    async with engine.begin() as conn:
        # await conn.run_sync(Base.metadata.create_all) 
        pass 

@app.get("/")
async def root():
    return {"message": "SoilSync AI Backend is running. Welcome to the future of Kenyan agriculture!"}