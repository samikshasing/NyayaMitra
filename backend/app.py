
import os
import json
import re

from flask import Flask, request, jsonify
from flask_cors import CORS
from google import genai

app = Flask(__name__)
CORS(app)

# Gemini configuration
api_key = os.environ.get("GEMINI_API_KEY")
client = genai.Client(api_key=api_key) if api_key else None

# Existing chatbot instructions
SYSTEM_INSTRUCTION = """
You are NyayaMitra, an Indian legal-awareness assistant.
Explain Indian legal concepts in simple language.
Provide general legal information, not personalized legal representation.
Never invent laws, legal sections, court judgments, or official links.
If uncertain, say so. Recommend official sources or a qualified lawyer.
For emergencies, advise contacting the appropriate emergency service.
You are an AI assistant, not a lawyer.
"""

# Complaint generator instructions
GENERATOR_INSTRUCTION = """
You are NyayaMitra, an Indian complaint and application drafting assistant.

Identify the likely complaint category from the user's description.
Create a formal, clear complaint or application in English.
Use only facts provided by the user.
Do not invent names, dates, evidence, laws, or legal sections.
Use placeholders for missing details.
Give practical, general submission guidance.
Do not claim that the complaint has been submitted.

Return ONLY a valid JSON object with these three string fields:
{
  "category": "complaint category",
  "complaint": "complete formal complaint/application draft",
  "submission_guidance": "steps for submitting the complaint"
}
Do not include Markdown fences or extra text.
"""


def parse_ai_json(text):
    if not text:
        raise ValueError("Empty AI response")

    text = text.strip()
    text = re.sub(r"^```(?:json)?\s*", "", text)
    text = re.sub(r"\s*```$", "", text)
    return json.loads(text)


def find_official_portal(category):
    category = category.lower()

    if any(word in category for word in [
        "cybercrime", "cyber crime", "online fraud",
        "online scam", "digital fraud"
    ]):
        return {
            "portal_name": "National Cyber Crime Reporting Portal",
            "official_url": "https://cybercrime.gov.in"
        }

    if any(word in category for word in [
        "consumer", "defective product", "refund",
        "consumer complaint"
    ]):
        return {
            "portal_name": "National Consumer Helpline",
            "official_url": "https://consumerhelpline.gov.in"
        }

    if any(word in category for word in [
        "public grievance", "government service",
        "government department"
    ]):
        return {
            "portal_name": "CPGRAMS Public Grievance Portal",
            "official_url": "https://pgportal.gov.in"
        }

    if any(word in category for word in [
        "women", "domestic violence", "harassment of a woman"
    ]):
        return {
            "portal_name": "National Commission for Women",
            "official_url": "https://www.ncw.gov.in"
        }

    return {
        "portal_name": None,
        "official_url": None
    }


@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "NyayaMitra Gemini backend is running.",
        "endpoints": ["/chat", "/generate_complaint"]
    })


# EXISTING CHATBOT — KEPT
@app.route("/chat", methods=["POST"])
def chat():
    if client is None:
        return jsonify({
            "error": "Gemini API key is not configured."
        }), 500

    data = request.get_json(silent=True) or {}
    message = data.get("message", "")

    if not isinstance(message, str) or not message.strip():
        return jsonify({
            "error": "Please provide a legal question."
        }), 400

    if len(message) > 4000:
        return jsonify({
            "error": "Your question is too long. Please shorten it."
        }), 400

    try:
        response = client.models.generate_content(
            model="gemini-3.5-flash-lite",
            contents=message.strip(),
            config={
                "system_instruction": SYSTEM_INSTRUCTION,
                "temperature": 0.2,
                "max_output_tokens": 1200
            }
        )

        answer = response.text

        if not answer:
            return jsonify({
                "error": "Gemini did not return an answer."
            }), 502

        return jsonify({"answer": answer})

    except Exception:
        app.logger.exception("Chat request failed")
        return jsonify({
            "error": "Gemini chat failed. Check the backend terminal."
        }), 502


# NEW COMPLAINT GENERATOR
@app.route("/generate_complaint", methods=["POST"])
def generate_complaint():
    if client is None:
        return jsonify({
            "error": "Gemini API key is not configured."
        }), 500

    data = request.get_json(silent=True) or {}

    # Accept the field names used by the Flutter screen.
    issue = data.get("issue", data.get("message", ""))
    name = data.get("name", "")
    location = data.get("location", "")

    if not isinstance(issue, str) or not issue.strip():
        return jsonify({
            "error": "Please describe your problem."
        }), 400

    if len(issue) > 6000:
        return jsonify({
            "error": "Your description is too long."
        }), 400

    if not isinstance(name, str) or not isinstance(location, str):
        return jsonify({
            "error": "Name and location must be text."
        }), 400

    prompt = f"""
User's problem:
{issue.strip()}

User's name:
{name.strip() or "[Name not provided]"}

User's location:
{location.strip() or "[Location not provided]"}

Identify the likely category, draft a formal complaint,
and provide general submission guidance.
Return the required JSON object only.
"""

    try:
        response = client.models.generate_content(
            model="gemini-3.5-flash-lite",
            contents=prompt,
            config={
                "system_instruction": GENERATOR_INSTRUCTION,
                "temperature": 0.2,
                "max_output_tokens": 2200
            }
        )

        result = parse_ai_json(response.text)

        category = result.get("category", "General complaint")
        complaint = result.get("complaint", "")
        guidance = result.get("submission_guidance", "")

        if not all(isinstance(value, str) for value in [
            category, complaint, guidance
        ]):
            raise ValueError("Invalid response fields")

        if not complaint.strip():
            raise ValueError("Empty complaint draft")

        portal = find_official_portal(category)

        return jsonify({
            "category": category.strip(),
            "complaint": complaint.strip(),
            "application": complaint.strip(),
            "draft": complaint.strip(),
            "submission_guidance": guidance.strip(),
            "guidance": guidance.strip(),
            "official_url": portal["official_url"],
            "portal_url": portal["official_url"],
            "portal_name": portal["portal_name"],
            "disclaimer": (
                "Review and verify this draft before submitting it. "
                "The complaint has not been filed automatically."
            )
        })

    except Exception:
        app.logger.exception("Complaint generation failed")
        return jsonify({
            "error": (
                "Could not generate the complaint. "
                "Check the backend terminal for details."
            )
        }), 502


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
