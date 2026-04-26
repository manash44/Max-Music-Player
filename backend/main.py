import os
import uuid
from urllib.parse import quote_plus
from fastapi import FastAPI, BackgroundTasks, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
import yt_dlp

app = FastAPI(title="Music Player API", description="API for cross-platform music player")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

DOWNLOAD_DIR = "downloads"
if not os.path.exists(DOWNLOAD_DIR):
    os.makedirs(DOWNLOAD_DIR)

def delete_file(path: str):
    if os.path.exists(path):
        os.remove(path)

@app.get("/")
def read_root():
    return {"status": "ok", "message": "Resonance Backend is running."}

@app.get("/api/info")
def get_video_info(url: str):
    try:
        ydl_opts = {'quiet': True, 'skip_download': True}
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info_dict = ydl.extract_info(url, download=False)
            return {
                "id": info_dict.get("id"),
                "title": info_dict.get("title"),
                "thumbnail": info_dict.get("thumbnail"),
                "duration": info_dict.get("duration_string"),
            }
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@app.get("/api/download")
def download_youtube_audio(url: str, background_tasks: BackgroundTasks):
    try:
        task_id = str(uuid.uuid4())
        output_template = f'{DOWNLOAD_DIR}/{task_id}.%(ext)s'
        
        ydl_opts = {
            'format': 'bestaudio/best',
            'outtmpl': output_template,
            'postprocessors': [{
                'key': 'FFmpegExtractAudio',
                'preferredcodec': 'mp3',
                'preferredquality': '192',
            }],
            'quiet': True,
        }
        
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info_dict = ydl.extract_info(url, download=True)
            title = info_dict.get("title", 'audio')
            
        file_path = f"{DOWNLOAD_DIR}/{task_id}.mp3"
        safe_title = quote_plus(title)
        
        # Schedule the file to be deleted after sending
        background_tasks.add_task(delete_file, file_path)
        
        return FileResponse(
            path=file_path, 
            media_type='audio/mpeg', 
            filename=f"{safe_title}.mp3"
        )
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))
