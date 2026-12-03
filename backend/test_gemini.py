
import os
from google import genai

api_key = os.environ.get("GEMINI_API_KEY")

if not api_key:
    print("ERROR: Gemini API key is not set in this terminal.")
else:
    try:
        client = genai.Client(api_key=api_key)

        response = client.models.generate_content(
            model="gemini-2.5-flash",
            contents="Say hello in one sentence."
        )

        print("SUCCESS!")
        print(response.text)

    except Exception as e:
        print("TEST FAILED:")
        print(type(e).__name__)
        print(e)
