# NyayaMitra – AI-Powered Legal Awareness Assistant

NyayaMitra is an AI-powered mobile application designed to improve access to legal awareness and simplify complaint drafting. It provides a user-friendly platform where users can ask general legal questions, understand common legal issues, and generate formal complaints or applications with relevant submission guidance.

## About the Project

NyayaMitra aims to make basic legal information more accessible to the general public through artificial intelligence and mobile technology. The application integrates a Flutter frontend, a Python Flask backend, Firebase Authentication, and the Google Gemini API.

Users can describe their problems in simple language, receive general legal information, and generate structured complaint drafts based on the details they provide.

## Features

- **User Authentication:** Registration and login using Firebase Authentication.
- **AI Legal Chatbot:** Provides general legal information and answers legal queries in simple language using Google Gemini AI.
- **AI Complaint Generator:** Generates formal complaints or applications based on user-provided information.
- **Complaint Categorization:** Identifies the likely category of a user's complaint.
- **Submission Guidance:** Provides general instructions and relevant official portal links when available.
- **User-Friendly Interface:** Offers a mobile interface developed using Flutter.

## Technology Stack

| Technology              | Purpose                                    |
| ----------------------- | ------------------------------------------ |
| Flutter                 | Mobile application development             |
| Dart                    | Frontend programming                       |
| Python                  | Backend programming                        |
| Flask                   | Backend API development                    |
| Google Gemini API       | AI chatbot and complaint generation        |
| Firebase Authentication | User registration and login                |
| JSON                    | Data exchange between frontend and backend |
| Flask-CORS              | Cross-origin request handling              |

## System Architecture

```text
User
  |
  v
Flutter Mobile Application
  |
  +---- Firebase Authentication
  |
  v
Python Flask Backend
  |
  v
Google Gemini API
  |
  v
AI-Generated Response
  |
  v
JSON Response
  |
  v
Flutter Application
  |
  v
Legal Information or Complaint Draft
```

## Project Structure

```text
NyayaMitra/
├── android/
│   └── app/
├── backend/
│   └── app.py
├── lib/
│   ├── main.dart
│   ├── login_screen.dart
│   ├── registration_screen.dart
│   └── assistant_screen.dart
├── pubspec.yaml
└── README.md
```

The structure above represents the main project files. Additional files and folders may be present in the complete project.

## Installation and Setup

### Prerequisites

Ensure that the following tools and services are available:

- Flutter SDK
- Dart SDK
- Python 3
- Android Studio or Visual Studio Code
- A Firebase project with Authentication configured
- A Google Gemini API key

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd NyayaMitra
```

Replace `YOUR_GITHUB_REPOSITORY_URL` with the actual URL of your GitHub repository.

### 2. Install Flutter Dependencies

Run the following command from the project root directory:

```bash
flutter pub get
```

### 3. Configure Firebase

1. Create a Firebase project or use an existing project.
2. Register the Android application using its correct application ID.
3. Configure Firebase for the Flutter application.
4. Enable Email/Password authentication in the Firebase Console.
5. Add the required Firebase configuration to the project.

### 4. Configure the Backend

Navigate to the backend directory:

```bash
cd backend
```

Install the required Python packages:

```bash
pip install flask flask-cors google-genai
```

Configure the Gemini API key in PowerShell:

```powershell
$env:GEMINI_API_KEY = "YOUR_GEMINI_API_KEY"
```

Replace the placeholder with your own API key. Do not hardcode or publish private API credentials.

### 5. Start the Flask Backend

From the `backend` directory, run:

```bash
python app.py
```

The Flask backend runs on port `5000` by default.

### 6. Run the Flutter Application

Open another terminal in the project root directory and execute:

```bash
flutter run
```

For testing on a physical Android device, configure the backend URL in the Flutter application to use the computer's reachable IP address. Ensure that the device can communicate with the backend.

## API Endpoints

| Endpoint              | HTTP Method | Description                                        |
| --------------------- | ----------- | -------------------------------------------------- |
| `/`                   | GET         | Checks backend availability                        |
| `/chat`               | POST        | Processes general legal questions using Gemini AI  |
| `/generate_complaint` | POST        | Generates complaint drafts and submission guidance |

The POST endpoints receive request data in JSON format and return JSON responses to the Flutter application.

## Project Objectives

- Improve access to basic legal awareness.
- Provide general legal information through an AI-powered chatbot.
- Simplify the preparation of formal complaints and applications.
- Identify likely complaint categories from user descriptions.
- Guide users toward relevant complaint-submission channels.
- Demonstrate the integration of mobile application development, authentication, backend APIs, and generative AI.

## Future Enhancements

- AI-powered legal document analysis.
- Support for multiple Indian languages.
- Improved recommendations using verified official resources.
- Complaint document export and download functionality.
- Expanded legal information resources and guidance.

## Disclaimer

NyayaMitra is intended for general legal awareness and informational purposes only. It does not replace professional legal advice or the services of a qualified lawyer. AI-generated information and complaint drafts may contain errors and should be verified before use. The application does not automatically submit complaints to authorities.

## Developer Information

**Name:** Samiksha Sing

## Conclusion

NyayaMitra demonstrates how artificial intelligence and mobile technology can be integrated to support legal awareness and complaint drafting. By combining Flutter, Firebase Authentication, Flask, and Google Gemini AI, the project aims to provide a convenient and accessible platform for understanding common legal issues and preparing complaint documents.
