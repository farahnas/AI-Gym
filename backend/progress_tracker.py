# progress_tracker.py
import matplotlib.pyplot as plt
import os

class ProgressTracker:
    def __init__(self):
        self.data = {
            "squat": {"angles": [], "counts": []},
            "curl": {"angles": [], "counts": []},
            "situp": {"angles": [], "counts": []}
        }
        os.makedirs("progress_plots", exist_ok=True)

    def log(self, exercise_type, state):
        if exercise_type == "curl":
            angles = state["left_angle"] + state["right_angle"]
        elif exercise_type == "squat":
            angles = state["left_angle"] + state["right_angle"]
        elif exercise_type == "situp":
            angles = state["body_angles"]
        self.data[exercise_type]["angles"].extend(angles)
        self.data[exercise_type]["counts"].append(state["counter"])

    def plot(self, exercise_type):
        plt.figure(figsize=(10, 6))
        if exercise_type == "squat":
            plt.title("Squat Progress Analysis")
            plt.plot(self.data[exercise_type]["angles"], label='Knee Angles')
            plt.axhline(y=140, color='r', linestyle='--', label='Target Depth')
        elif exercise_type == "curl":
            plt.title("Bicep Curl Progress Analysis")
            plt.plot(self.data[exercise_type]["angles"], label='Elbow Angles')
            plt.axhline(y=30, color='r', linestyle='--', label='Full Curl Target')
        elif exercise_type == "situp":
            plt.title("Situp Progress Analysis")
            plt.plot(self.data[exercise_type]["angles"], label='Body Angles')
            plt.axhline(y=40, color='r', linestyle='--', label='Full Situp Target')

        plt.xlabel("Frames")
        plt.ylabel("Angles (Degrees)")
        plt.legend()
        plt.grid(True)
        plot_path = f"progress_plots/{exercise_type}_progress.png"
        plt.savefig(plot_path)
        plt.close()
        return plot_path

    def reset(self):
        for exercise in self.data.values():
            exercise["angles"].clear()
            exercise["counts"].clear()
        for file in os.listdir("progress_plots"):
            os.remove(os.path.join("progress_plots", file))