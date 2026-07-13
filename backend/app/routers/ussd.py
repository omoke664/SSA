from fastapi import APIRouter, Form, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from app.database import get_db
from app.models import Farmer, UssdSession

router = APIRouter()

@router.post("/ussd")
async def ussd_callback(
    sessionId: str = Form(...),
    phoneNumber: str = Form(...),
    text: str = Form(""),
    db: AsyncSession = Depends(get_db)
):
    response = ""
    
    # 1. First request: Show Language Selection
    if text == "":
        response = "CON Karibu SoilSync AI. Chagua lugha / Choose language:\n1. Kiswahili\n2. English"
        
    else:
        # Parse the user's input path (e.g., "1*2" means they chose 1, then 2)
        parts = text.split("*")
        
        # 2. Handle Language Selection
        if parts[0] == "1":  # Kiswahili
            if len(parts) == 1:
                response = "CON SoilSync AI. Chagua huduma:\n1. Mapendekezo ya Mbolea\n2. Hali ya Hewa\n3. Wasiliana na Afisa\n4. Weka Maoni"
            elif len(parts) == 2:
                if parts[1] == "1":
                    # TODO: In the future, query the DB for this farmer's specific soil data
                    # For now, return a hardcoded recommendation
                    response = "END Udongo wako unahitaji NPK. Tumia 50kg/acre. Epuka mbolea yenye nitrojeni nyingi. Asante!"
                elif parts[1] == "2":
                    response = "END Hali ya hewa leo: Jua kali. Mvua inatarajiwa kesho. Umwagilie mazao yako asubuhi."
                else:
                    response = "END Chaguo si sahihi. Jaribu tena."
                    
        elif parts[0] == "2":  # English
            if len(parts) == 1:
                response = "CON SoilSync AI. Select service:\n1. Fertilizer Recommendation\n2. Weather Alert\n3. Contact Officer\n4. Submit Feedback"
            elif len(parts) == 2:
                if parts[1] == "1":
                    response = "END Your soil needs NPK. Apply 50kg/acre. Avoid high-nitrogen fertilizer. Thank you!"
                elif parts[1] == "2":
                    response = "END Weather today: Hot sun. Rain expected tomorrow. Water your crops in the morning."
                else:
                    response = "END Invalid choice. Please try again."
        else:
            response = "END Invalid language selection. Please dial *384*77# again."

    return response