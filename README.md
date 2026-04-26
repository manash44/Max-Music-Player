# Max Music Player 🎵

A powerful, cross-platform music player ecosystem consisting of a FastAPI backend, a Flutter mobile application, and a React/Vite web application. This application allows you to listen to local music, stream from online sources, and download YouTube audio for offline playback.

## 🌟 Features

* **Cross-Platform**: Available on Mobile (Android/iOS) and Web.
* **YouTube Integration**: Search, stream, and download audio directly from YouTube.
* **Local Playback**: Play locally stored music and videos on your device.
* **Background Playback**: Support for background audio playback on mobile devices.
* **Clean UI**: Modern, intuitive user interface.

## 🏗️ Project Structure

The repository is structured into three main components:

### 1. Backend (`/backend`)
A lightweight, fast API built with **FastAPI** and **Python**.
* Handles downloading audio from YouTube using `yt-dlp` and `ffmpeg`.
* Exposes endpoints for fetching video metadata and initiating downloads.

### 2. Mobile App (`/mobile`)
A rich mobile application built with **Flutter**.
* Uses `just_audio` for robust background audio playback.
* Integrates `youtube_player_flutter` and `youtube_explode_dart` for streaming.
* Manages local library with `on_audio_query` and `photo_manager`.

### 3. Web App (`/web`)
A responsive web interface built with **React**, **Vite**, and **TailwindCSS**.
* Fast and modern web client.

## 🚀 Getting Started

### Prerequisites
* **Backend**: Python 3.8+, FFmpeg
* **Mobile**: Flutter SDK 3.6.1+
* **Web**: Node.js (v18+)

### Running the Backend
1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Start the FastAPI server:
   ```bash
   uvicorn main:app --reload
   ```
   The API will be available at `http://localhost:8000`.

### Running the Mobile App
1. Navigate to the mobile directory:
   ```bash
   cd mobile
   ```
2. Get Flutter packages:
   ```bash
   flutter pub get
   ```
3. Run the app on an emulator or connected device:
   ```bash
   flutter run
   ```

### Running the Web App
1. Navigate to the web directory:
   ```bash
   cd web
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the Vite development server:
   ```bash
   npm run dev
   ```

## 🛠️ Built With

* **Backend**: [FastAPI](https://fastapi.tiangolo.com/), [yt-dlp](https://github.com/yt-dlp/yt-dlp), FFmpeg
* **Mobile**: [Flutter](https://flutter.dev/), just_audio, provider
* **Web**: [React](https://reactjs.org/), [Vite](https://vitejs.dev/), Tailwind CSS

## 📄 License

This project is open-source and available under the MIT License.
