from utils import calc_angle
import mediapipe as mp

# Drawing utility (for optional debugging or later saving landmarks)
mp_drawing = mp.solutions.drawing_utils

# Shared state per exercise
curl_state = {
    "counter": 0,
    "state": None,
    "feedback": "Start moving!",
    "range_flag": False,
    "left_angle": [],
    "right_angle": []
}

squat_state = {
    "counter": 0,
    "state": None,
    "feedback": "Start moving!",
    "left_angle": [],
    "right_angle": []
}

situp_state = {
    "counter": 0,
    "state": None,
    "feedback": "Start moving!",
    "range_flag": False,
    "halfway": False,
    "body_angles": []
}

# Getter to access selected state
def get_shared_state(exercise):
    if exercise == "curl":
        return curl_state
    elif exercise == "squat":
        return squat_state
    elif exercise == "situp":
        return situp_state

# Reset state before a new session (optional)
def reset_shared_state():
    curl_state.update({"counter": 0, "state": None, "feedback": "Start moving!", "range_flag": False})
    curl_state["left_angle"].clear()
    curl_state["right_angle"].clear()

    squat_state.update({"counter": 0, "state": None, "feedback": "Start moving!"})
    squat_state["left_angle"].clear()
    squat_state["right_angle"].clear()

    situp_state.update({"counter": 0, "state": None, "feedback": "Start moving!", "range_flag": False})
    situp_state["angles"].clear()


def recognise_curl(results):
    landmarks = results.pose_landmarks.landmark
    state = curl_state

    try:
        # Left arm
        lw = [landmarks[15].x, landmarks[15].y]
        ls = [landmarks[11].x, landmarks[11].y]
        le = [landmarks[13].x, landmarks[13].y]

        # Right arm
        rw = [landmarks[16].x, landmarks[16].y]
        rs = [landmarks[12].x, landmarks[12].y]
        re = [landmarks[14].x, landmarks[14].y]

        la = calc_angle(ls, le, lw)
        ra = calc_angle(rs, re, rw)

        state["left_angle"].append(int(la))
        state["right_angle"].append(int(ra))

        if la > 160 and ra > 160:
            if not state["range_flag"]:
                state["feedback"] = 'Did not curl completely.'
            else:
                state["feedback"] = 'Good rep!'
            state["state"] = 'Down'

        elif la > 50 and ra > 50 and state["state"] == 'Down':
            state["range_flag"] = False
            state["feedback"] = ''

        elif la < 30 and ra < 30 and state["state"] == 'Down':
            state["state"] = 'Up'
            state["feedback"] = 'Good rep!'
            state["range_flag"] = True
            state["counter"] += 1

    except:
        state["left_angle"].append(180)
        state["right_angle"].append(180)


def recognise_squat(results):
    landmarks = results.pose_landmarks.landmark
    state = squat_state

    try:
        # Left leg
        lh = [landmarks[23].x, landmarks[23].y]
        lk = [landmarks[25].x, landmarks[25].y]
        la = [landmarks[27].x, landmarks[27].y]

        # Right leg
        rh = [landmarks[24].x, landmarks[24].y]
        rk = [landmarks[26].x, landmarks[26].y]
        ra = [landmarks[28].x, landmarks[28].y]

        # Shoulders for form feedback
        ls = [landmarks[11].x, landmarks[11].y]
        rs = [landmarks[12].x, landmarks[12].y]

        la_angle = calc_angle(lh, lk, la)
        ra_angle = calc_angle(rh, rk, ra)

        state["left_angle"].append(int(la_angle))
        state["right_angle"].append(int(ra_angle))

        # Feedback on knee-shoulder alignment
        shoulder_dist = abs(ls[0] - rs[0])
        knee_dist = abs(lk[0] - rk[0])
        if shoulder_dist - knee_dist > 0.04:
            state["feedback"] = 'Open up your knees further apart to shoulder width!'
        else:
            state["feedback"] = ''

        # Standing
        if la_angle > 170 and ra_angle > 170:
            state["state"] = "Up"
            
        if la_angle < 165 and ra_angle < 165:
            feedback = 'Almost there... lower until height of hips!'

        # Deep squat
        if la_angle < 140 and ra_angle < 140 and state["state"] == "Up":
            state["state"] = "Down"
            state["feedback"] = 'Good rep!'
            state["counter"] += 1

    except:
        state["left_angle"].append(180)
        state["right_angle"].append(180)


def recognise_situp(results):
    landmarks = results.pose_landmarks.landmark
    state = situp_state

    try:
        left_hip = [landmarks[mp.pose.PoseLandmark.LEFT_HIP.value].x, landmarks[mp.pose.PoseLandmark.LEFT_HIP.value].y]
        left_knee = [landmarks[mp.pose.PoseLandmark.LEFT_KNEE.value].x, landmarks[mp.pose.PoseLandmark.LEFT_KNEE.value].y]
        left_heel = [landmarks[mp.pose.PoseLandmark.LEFT_HEEL.value].x, landmarks[mp.pose.PoseLandmark.LEFT_HEEL.value].y]
        left_shoulder = [landmarks[mp.pose.PoseLandmark.LEFT_SHOULDER.value].x, landmarks[mp.pose.PoseLandmark.LEFT_SHOULDER.value].y]

        # CALCULATE ANGLES 
        angle_knee = calc_angle(left_hip, left_knee, left_heel)
        angle_body = calc_angle(left_shoulder, left_hip, left_knee)
        state.setdefault("body_angles", []).append(int(angle_body))

        if (angle_body < 80 and angle_body > 50) and state["state"] == "Down":
            state["halfway"] = True

        if angle_body < 40 and state["state"] == "Down":
            state["state"] = "Up"
            state["range_flag"] = True

        if angle_body > 90 and angle_knee < 60:
            state["state"] = "Down"

            if state.get("halfway", True):           # False
                if state.get("range_flag", True):    # False
                    state["counter"] += 1
                    state["feedback"] = "Good repetition!"
                else:
                    state["feedback"] = "Did not perform sit up completely."

                state["range_flag"] = False
                state["halfway"] = False

        if angle_knee > 70:
            state["feedback"] = "Keep legs tucked in closer"

    except:
        state.setdefault("body_angles", []).append(180)

