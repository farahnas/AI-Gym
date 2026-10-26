# 🏋️‍♂️ AI Gym Trainer

## 📌 Overview
**AI Gym Trainer** is a fitness application that leverages **computer vision** and **pose estimation** to provide **real-time feedback** on exercise form.  
Currently, the app supports three exercises — **Squats**, **Bicep Curls**, and **Sit-ups** — with features like repetition tracking, form correction, and progress visualization.

---

## ✨ Features
- **Real-time Pose Analysis** – Accurate pose estimation powered by **MediaPipe**.
- **Supported Exercises**:
  - **Squats** – Knee angle tracking.
  - **Bicep Curls** – Elbow angle tracking.
  - **Sit-ups** – Body angle tracking.
- **Form Feedback** – Instant guidance to improve technique.
- **Automatic Rep Counting** – Tracks repetitions without manual input.
- **Progress Tracking** – Visual performance reports for workouts.
- **Cross-Platform** – Flutter frontend works seamlessly on **iOS** and **Android**.

---

## 🛠️ Technical Stack
- **Frontend**: Flutter (**Dart**)
- **Backend**: FastAPI (**Python**)
- **Computer Vision**: OpenCV, MediaPipe
- **Data Visualization**: Matplotlib

---

## 🚀 Installation

### 🔹 Backend Setup
```bash
# 1. Clone the repository
git clone https://github.com/farahnas/AI-Gym.git
cd AI-Gym/backend

# 2. Create a virtual environment
python -m venv venv
source venv/bin/activate   # On Windows: venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Run the backend server
uvicorn main:app --reload
```

### 🔹 Frontend Setup
```bash
# 1. Ensure Flutter is installed
# 2. Navigate to the frontend directory
cd frontend

# 3. Install dependencies
flutter pub get

# 4. Update backend IP in constants.dart
# 5. Run the app
flutter run
```

---

## 📖 Usage
1. Select an exercise from the home screen.
2. Position yourself in front of the camera.
3. Perform the exercise while receiving **real-time feedback**.
4. View a **workout summary** after completion.

---

## 📡 API Endpoints
| Method | Endpoint | Description | Parameters |
|--------|----------|-------------|------------|
| `POST` | `/analyze/` | Analyze a frame of exercise | `file` (image), `exercise_type` (string) |
| `GET`  | `/progress_plot/` | Retrieve progress visualization | `exercise_type` (string) |
| `GET`  | `/reset/` | Reset the session data | None |

---

## 📂 File Structure
```
.
├── backend/
│   ├── main.py              # FastAPI server and endpoints
│   ├── exercise_logic.py    # Exercise recognition logic
│   ├── progress_tracker.py  # Progress tracking and visualization
│   ├── utils.py             # Utility functions
│   ├── models.py            # Pydantic models
│   └── requirements.txt     # Python dependencies
└── frontend/
    ├── lib/
    │   ├── main.dart        # Main app widget
    │   ├── screens/         # UI screens
    │   │   ├── camera_screen.dart
    │   │   └── workout_summary_screen.dart
    │   └── services/        # API & constants
    │       ├── api_service.dart
    │       └── constants.dart
    └── pubspec.yaml         # Flutter dependencies
```

---

## ⚙️ Configuration
- Set the backend server address in:  
  `frontend/lib/services/constants.dart`
- Allow **camera permissions** for full functionality.

---

## 🔮 Future Improvements
- Add more exercises.
- Implement **user accounts** & workout history.
- Add **voice feedback**.
- Enhance form detection algorithms.
- Enable **social sharing** of progress.

---

## 📜 License
This project is open-source under the **MIT License**.

---

## 🙏 Acknowledgments
- **MediaPipe** – For pose estimation models.
- **FastAPI** – For efficient backend development.
- **Flutter** – For the smooth, cross-platform UI.
