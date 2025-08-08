import cv2
import mediapipe as mp
from exercise_logic import recognise_curl, recognise_squat, recognise_situp

mp_pose = mp.solutions.pose
pose = mp_pose.Pose(min_detection_confidence=0.5, min_tracking_confidence=0.5)
mp_drawing = mp.solutions.drawing_utils

def process_frame(image, user_choice, session_state):
    image = cv2.flip(image, 1)
    rgb = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    results = pose.process(rgb)

    if results.pose_landmarks:
        if user_choice == "squat":
            recognise_squat(results, session_state)
        elif user_choice == "curl":
            recognise_curl(results, session_state)
        elif user_choice == "situp":
            recognise_situp(results, session_state)

    return results, session_state
