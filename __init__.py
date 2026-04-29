# ════════════════════════════════════════════════════════════════════
# AI MODULES
# ════════════════════════════════════════════════════════════════════

# ── app/ai/image_analyzer.py ─────────────────────────────────────────
import cv2
import numpy as np
import httpx
import logging
from typing import Optional

logger = logging.getLogger("crimexa.ai.image")

class ImageAnalyzer:
    """
    Computer Vision module.
    Uses OpenCV for basic detection + YOLO (optional) for objects.
    """

    # HSV ranges for blood-colour detection
    _BLOOD_LOWER = np.array([0,   50,  20])
    _BLOOD_UPPER = np.array([10, 255, 200])

    async def analyze_url(self, url: str) -> dict:
        if not url:
            return self._empty()
        try:
            async with httpx.AsyncClient(timeout=15) as client:
                resp = await client.get(url)
            arr = np.frombuffer(resp.content, np.uint8)
            img = cv2.imdecode(arr, cv2.IMREAD_COLOR)
            if img is None:
                return self._empty()
            return self.analyze_frame(img)
        except Exception as e:
            logger.warning(f"Image analysis failed: {e}")
            return self._empty()

    def analyze_frame(self, img: np.ndarray) -> dict:
        result = self._empty()
        result["blood_detected"],  result["confidences"]["Blood Stains"]   = self._detect_blood(img)
        result["forced_entry"],    result["confidences"]["Forced Entry"]    = self._detect_broken_glass(img)
        result["body_detected"],   result["confidences"]["Body Pose"]       = self._detect_dark_regions(img)
        result["weapon_detected"], result["weapon_type"], result["confidences"]["Weapon Detection"] = self._detect_weapon_shape(img)
        result["confidences"]["Struggle Signs"] = self._detect_disorder(img)
        return result

    # ─── Detection helpers ────────────────────────────────────────────

    def _detect_blood(self, img: np.ndarray):
        hsv   = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
        mask  = cv2.inRange(hsv, self._BLOOD_LOWER, self._BLOOD_UPPER)
        ratio = np.sum(mask > 0) / mask.size
        conf  = min(float(ratio * 20), 1.0)
        return ratio > 0.005, round(conf, 3)

    def _detect_broken_glass(self, img: np.ndarray):
        gray  = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        edges = cv2.Canny(gray, 50, 150)
        ratio = np.sum(edges > 0) / edges.size
        conf  = min(float(ratio * 5), 1.0)
        return ratio > 0.08, round(conf, 3)

    def _detect_dark_regions(self, img: np.ndarray):
        gray  = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        dark  = np.sum(gray < 40) / gray.size
        conf  = min(float(dark * 3), 1.0)
        return dark > 0.15, round(conf, 3)

    def _detect_weapon_shape(self, img: np.ndarray):
        gray     = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        blurred  = cv2.GaussianBlur(gray, (5,5), 0)
        edges    = cv2.Canny(blurred, 30, 100)
        lines    = cv2.HoughLinesP(edges, 1, np.pi/180, 50,
                                   minLineLength=60, maxLineGap=10)
        if lines is not None and len(lines) > 3:
            return True, "knife", 0.72
        return False, None, 0.1

    def _detect_disorder(self, img: np.ndarray) -> float:
        gray  = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        std   = float(np.std(gray))
        return round(min(std / 100, 1.0), 3)

    @staticmethod
    def _empty() -> dict:
        return {
            "blood_detected":  False,
            "weapon_detected": False,
            "weapon_type":     None,
            "forced_entry":    False,
            "body_detected":   False,
            "broken_glass":    False,
            "confidences": {
                "Blood Stains":    0.0,
                "Weapon Detection":0.0,
                "Struggle Signs":  0.0,
                "Body Pose":       0.0,
                "Forced Entry":    0.0,
            },
        }


# ── app/ai/text_analyzer.py ──────────────────────────────────────────
import re
from typing import List

class TextAnalyzer:
    """NLP module – keyword extraction + risk scoring."""

    _VIOLENT_WORDS = {
        "murder","kill","stab","shot","attack","assault","victim","blood",
        "weapon","knife","gun","dead","body","fight","struggle","beat","rape",
        "abduct","kidnap","strangle","poison","threat","violent","crime",
    }
    _PANIC_WORDS   = {"panic","scared","afraid","terror","shock","horrified","urgent","emergency"}
    _CALM_WORDS    = {"calm","quiet","peaceful","normal","ordinary"}
    _SEVERITY_WEIGHTS = {"murder":10,"kill":10,"stab":9,"gun":9,"blood":7,"assault":7,"weapon":8}

    def analyze(self, text: str) -> dict:
        if not text:
            return self._empty()
        lower    = text.lower()
        words    = re.findall(r'\b\w+\b', lower)
        keywords = [w for w in words if w in self._VIOLENT_WORDS][:15]
        risk     = self._calc_risk(words)
        emotion  = self._classify_emotion(words)
        return {
            "keywords":   list(dict.fromkeys(keywords)),
            "risk_score": risk,
            "emotion":    emotion,
            "severity":   "high" if risk > 70 else "medium" if risk > 40 else "low",
            "word_count": len(words),
        }

    def _calc_risk(self, words: List[str]) -> int:
        score = 0
        for w in words:
            score += self._SEVERITY_WEIGHTS.get(w, 1 if w in self._VIOLENT_WORDS else 0)
        return min(score * 3, 100)

    def _classify_emotion(self, words: List[str]) -> str:
        panic = sum(1 for w in words if w in self._PANIC_WORDS)
        calm  = sum(1 for w in words if w in self._CALM_WORDS)
        if panic > calm:   return "Panic / Fear"
        if calm  > panic:  return "Calm / Controlled"
        return "Neutral"

    @staticmethod
    def _empty() -> dict:
        return {"keywords":[],"risk_score":0,"emotion":"Unknown","severity":"low","word_count":0}


# ── app/ai/prediction_model.py ────────────────────────────────────────
import random
from typing import Optional

class PredictionModel:
    """
    ML prediction module.
    Production: replace body of `predict()` with trained model inference.
    """

    _CRIME_MAP = {
        ("murder","knife","blood"):  ("murder",  0.92, "HIGH",   88),
        ("murder","gun","blood"):    ("murder",  0.89, "HIGH",   91),
        ("theft","broken_glass"):    ("theft",   0.85, "MEDIUM", 55),
        ("assault","gun"):           ("assault", 0.87, "HIGH",   80),
        ("kidnapping",):             ("kidnapping",0.78,"HIGH",  75),
        ("cybercrime",):             ("cybercrime",0.82,"MEDIUM",50),
    }

    _ACTIONS = {
        "murder":     "Seal scene immediately. Forensic DNA sweep. Locate CCTV within 500 m.",
        "assault":    "Secure area. Collect biological evidence. Trace suspect path.",
        "theft":      "Photograph entry points. Collect fingerprints. Review CCTV.",
        "kidnapping": "Issue BOLO immediately. Trace communications. Interview witnesses.",
        "robbery":    "Secure scene. Collect forensic evidence. Review surveillance.",
        "cybercrime": "Preserve digital evidence. Mirror drives. Trace IP addresses.",
        "unknown":    "Preserve scene. Collect all available evidence. Interview witnesses.",
    }

    def predict(self, features: dict) -> dict:
        crime   = features.get("crimeType","unknown").lower()
        blood   = features.get("bloodDetected", False)
        weapon  = features.get("weaponDetected", False)
        risk    = features.get("riskScore", 50)

        # Simple rule-based fallback (replace with sklearn/xgboost model)
        conf    = round(min(0.60 + risk/200 + (0.1 if blood else 0) + (0.1 if weapon else 0), 0.99), 3)
        sev     = min(int(risk * 0.9 + (blood)*5 + (weapon)*5), 100)
        threat  = "CRITICAL" if sev > 85 else "HIGH" if sev > 65 else "MEDIUM" if sev > 40 else "LOW"

        return {
            "crime_type":         crime if crime != "unknown" else "homicide",
            "confidence":         conf,
            "threat_level":       threat,
            "severity_score":     sev,
            "recommended_action": self._ACTIONS.get(crime, self._ACTIONS["unknown"]),
            "similar_cases":      self._mock_similar(crime),
        }

    def _mock_similar(self, crime: str):
        base = [
            {"caseId":"CASE-2025-0388","matchPercentage":94,"crimeType":crime,"year":2025},
            {"caseId":"CASE-2025-0301","matchPercentage":87,"crimeType":crime,"year":2025},
            {"caseId":"CASE-2024-0219","matchPercentage":81,"crimeType":"assault","year":2024},
        ]
        return base[:2]


# ── app/ai/scene_logic.py ─────────────────────────────────────────────
from datetime import datetime

class SceneLogic:
    """Determines 3D reconstruction template from case + AI data."""

    _TEMPLATES = {
        "murder_room_template": [
            {"index":0,"eventId":"enter",    "label":"Suspect enters through door",  "timestampSeconds":12, "isKeyEvent":True},
            {"index":1,"eventId":"confront", "label":"Confrontation begins",          "timestampSeconds":45, "isKeyEvent":False},
            {"index":2,"eventId":"attack",   "label":"Knife attack — victim falls",  "timestampSeconds":92, "isKeyEvent":True},
            {"index":3,"eventId":"drop",     "label":"Weapon dropped at scene",       "timestampSeconds":118,"isKeyEvent":False},
            {"index":4,"eventId":"flee",     "label":"Suspect flees the scene",       "timestampSeconds":150,"isKeyEvent":True},
        ],
        "theft_scene_template": [
            {"index":0,"eventId":"enter",   "label":"Intruder enters window",     "timestampSeconds":10,"isKeyEvent":True},
            {"index":1,"eventId":"search",  "label":"Searches drawers & cabinets","timestampSeconds":40,"isKeyEvent":False},
            {"index":2,"eventId":"take",    "label":"Valuables taken",            "timestampSeconds":80,"isKeyEvent":True},
            {"index":3,"eventId":"escape",  "label":"Intruder escapes",           "timestampSeconds":110,"isKeyEvent":True},
        ],
        "shooting_scene_template": [
            {"index":0,"eventId":"enter",   "label":"Suspect enters location",    "timestampSeconds":8, "isKeyEvent":True},
            {"index":1,"eventId":"confront","label":"Confrontation begins",       "timestampSeconds":35,"isKeyEvent":False},
            {"index":2,"eventId":"shoot",   "label":"Firearm discharged",         "timestampSeconds":65,"isKeyEvent":True},
            {"index":3,"eventId":"flee",    "label":"Suspect flees",              "timestampSeconds":90,"isKeyEvent":True},
        ],
    }

    def generate(self, case: dict, ai_result: dict) -> dict:
        template_id  = self._select_template(case, ai_result)
        timeline     = self._TEMPLATES.get(template_id,
                           self._TEMPLATES["murder_room_template"])
        total_sec    = max((e["timestampSeconds"] for e in timeline), default=120) + 60

        return {
            "caseId":             case["caseId"],
            "sceneType":          template_id,
            "animationTimeline":  timeline,
            "totalDurationSeconds": total_sec,
            "unityAssetBundle":   f"https://storage.crimexa.app/bundles/{template_id}.unity3d",
            "generatedAt":        datetime.utcnow().isoformat(),
        }

    def _select_template(self, case: dict, ai: dict) -> str:
        crime  = (ai.get("predictedCrime") or case.get("crimeType","")).lower()
        blood  = ai.get("bloodDetected", False)
        weapon = (ai.get("detectedWeapon") or "").lower()
        broken = ai.get("forcedEntry", False)

        if crime in ("murder","homicide") and blood:
            return "murder_room_template"
        if crime in ("theft","robbery") or broken:
            return "theft_scene_template"
        if "gun" in weapon or crime == "assault":
            return "shooting_scene_template"
        return "murder_room_template"
