from pydantic import BaseModel
from typing import Optional

class FeedbackResponse(BaseModel):
    feedback: str
    state: Optional[str] = None
    count: int