from fastapi import FastAPI, HTTPException, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from typing import List, Optional, Dict, Any
import uvicorn

app = FastAPI(
    title="EDUZ AI Microservices API",
    description="Dedicated AI Engine for University Recommendations, SOP/LOR Generation, Visa Simulators, and OCR Processing.",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Schemas ---

class RecommendationRequest(BaseModel):
    user_id: str
    gpa: float = Field(..., ge=0.0, le=4.0)
    budget_usd: float
    preferred_countries: List[str]
    ielts_score: Optional[float] = None
    gre_score: Optional[int] = None

class UniversityRecommendation(BaseModel):
    id: str
    name: str
    country: str
    match_percentage: float
    admission_chance: str
    estimated_cost: float
    reasons: List[str]

class SopRequest(BaseModel):
    student_name: str
    target_university: str
    target_course: str
    academic_background: str
    key_achievements: List[str]
    career_goals: str

class SopResponse(BaseModel):
    generated_sop: str
    word_count: int
    suggestions: List[str]

class VisaPracticeRequest(BaseModel):
    user_id: str
    target_country: str
    user_response: str
    conversation_history: List[Dict[str, str]] = []

class VisaPracticeResponse(BaseModel):
    feedback: str
    score: float
    next_question: str

# --- Provider Abstraction Layer ---

class LLMProvider:
    """Interchangeable provider for OpenAI, Gemini, or Claude"""
    def __init__(self, provider_name: str = "openai"):
        self.provider_name = provider_name

    async def generate_completion(self, prompt: str) -> str:
        # Abstract LLM orchestration
        return f"AI Generated response using {self.provider_name}: {prompt[:50]}..."

llm_service = LLMProvider(provider_name="gemini")

# --- Routes ---

@app.get("/")
async def root():
    return {"status": "online", "service": "EDUZ AI Engine v1.0.0"}

@app.post("/v1/ai/recommend-universities", response_model=List[UniversityRecommendation])
async def recommend_universities(request: RecommendationRequest):
    # AI University Recommendation algorithm logic
    matches = [
        UniversityRecommendation(
            id="uni_stanford",
            name="Stanford University",
            country="United States",
            match_percentage=94.5,
            admission_chance="High",
            estimated_cost=55000.0,
            reasons=["Strong alignment with computer science focus", "IELTS score meets minimum 7.5 criteria", "Budget within financial threshold"]
        ),
        UniversityRecommendation(
            id="uni_oxford",
            name="University of Oxford",
            country="United Kingdom",
            match_percentage=89.0,
            admission_chance="Medium",
            estimated_cost=42000.0,
            reasons=["Top research opportunities", "Matches academic honors history"]
        ),
        UniversityRecommendation(
            id="uni_toronto",
            name="University of Toronto",
            country="Canada",
            match_percentage=96.2,
            admission_chance="Very High",
            estimated_cost=38000.0,
            reasons=["Exceptional post-grad work opportunity", "GPA threshold well exceeded"]
        )
    ]
    return matches

@app.post("/v1/ai/generate-sop", response_model=SopResponse)
async def generate_sop(request: SopRequest):
    prompt = f"Write a compelling Statement of Purpose for {request.student_name} applying for {request.target_course} at {request.target_university}."
    generated_text = (
        f"Statement of Purpose\n\n"
        f"My academic journey has always been guided by a profound interest in {request.target_course}. "
        f"With a strong background in {request.academic_background}, I am eager to contribute to the vibrant academic community at {request.target_university}.\n\n"
        f"Throughout my studies, I achieved significant milestones including {', '.join(request.key_achievements)}. "
        f"Looking forward, my ultimate goal is {request.career_goals}. Pursuing my degree at {request.target_university} is the crucial step toward fulfilling this vision."
    )
    return SopResponse(
        generated_sop=generated_text,
        word_count=len(generated_text.split()),
        suggestions=["Highlight technical projects further", "Elaborate slightly more on career goals after 5 years"]
    )

@app.post("/v1/ai/visa-interview-practice", response_model=VisaPracticeResponse)
async def visa_interview_practice(request: VisaPracticeRequest):
    return VisaPracticeResponse(
        feedback="Excellent clarity. Make sure to emphasize strong financial ties to your home country.",
        score=9.2,
        next_question="Why did you choose this specific university over options available in your home country?"
    )

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
