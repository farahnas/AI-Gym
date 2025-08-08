# main.py
from fastapi import FastAPI, UploadFile, Form, File
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse, FileResponse
import cv2
import numpy as np
import mediapipe as mp
import traceback
import os
from exercise_logic import recognise_curl, recognise_squat, recognise_situp

from exercise_logic import (
    recognise_squat,
    recognise_curl,
    recognise_situp,
    get_shared_state,
    reset_shared_state
)
from utils import read_image_from_bytes
from models import FeedbackResponse
from progress_tracker import ProgressTracker

app = FastAPI(debug=True)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["*"]
)

mp_pose = mp.solutions.pose
pose = mp_pose.Pose()
progress_tracker = ProgressTracker()

@app.post("/analyze/", response_model=FeedbackResponse)
async def analyze_image(file: UploadFile = File(...), exercise_type: str = Form(...)):
    try:
        contents = await file.read()
        frame = read_image_from_bytes(contents)
        rgb_image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        results = pose.process(rgb_image)

        if results.pose_landmarks:
            if exercise_type == "squat":
                recognise_squat(results)
            elif exercise_type == "curl":
                recognise_curl(results)
            elif exercise_type == "situp":
                recognise_situp(results)
            state = get_shared_state(exercise_type)
            progress_tracker.log(exercise_type, state)
            progress_tracker.plot(exercise_type)
        else:
            state = get_shared_state(exercise_type)
            state["feedback"] = "No pose detected ❌"

        return FeedbackResponse(
            feedback=state["feedback"],
            count=state["counter"],
            state=state["state"]
        )

    except Exception as e:
        print("❌ Exception in /analyze/:", e)
        traceback.print_exc()
        return JSONResponse(status_code=500, content={"error": str(e)})

@app.get("/progress_plot/")
async def get_progress_plot(exercise_type: str):
    return FileResponse(
        progress_tracker.plot(exercise_type),
        media_type="image/png"
    )

@app.get("/reset/")
async def reset_session():
    reset_shared_state()
    progress_tracker.reset()
    return {"message": "Session reset successfully"}