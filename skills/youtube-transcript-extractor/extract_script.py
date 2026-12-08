import sys
import requests
from bs4 import BeautifulSoup
from youtube_transcript_api import YouTubeTranscriptApi

def get_youtube_title_alternative(video_url):
    try:
        response = requests.get(video_url)
        response.raise_for_status()
        soup = BeautifulSoup(response.text, "html.parser")
        title = soup.find("meta", property="og:title")
        return title["content"] if title else "제목을 찾을 수 없습니다"
    except Exception as e:
        return f"제목 추출 오류: {e}"

def fetch_transcript(video_id, language="ko"):
    try:
        api = YouTubeTranscriptApi()
        transcript_list = api.list(video_id)
        transcript = None
        lang_info = ""

        try:
            transcript = transcript_list.find_transcript([language])
            lang_info = transcript.language_code
        except Exception:
            try:
                transcript = transcript_list.find_generated_transcript([language])
                lang_info = transcript.language_code
            except Exception:
                try:
                    transcript = next(iter(transcript_list))
                    lang_info = transcript.language_code
                except Exception:
                    return "사용 가능한 자막이 없습니다."

        transcript_data = transcript.fetch()
        text_list = []
        for entry in transcript_data:
            if hasattr(entry, 'text') and entry.text:
                text_list.append(entry.text)
            elif isinstance(entry, dict) and 'text' in entry:
                text_list.append(entry['text'])

        full_text = ' '.join(text_list)
        return f"[{lang_info}] {full_text}"
    except Exception as e:
        return f"자막 추출 오류: {e}"

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("사용법: python extract_script.py [유튜브_영상_주소]")
        sys.exit(1)
        
    target_url = sys.argv[1]
    
    try:
        if "v=" in target_url:
            video_id = target_url.split("v=")[1].split("&")[0]
        elif "youtu.be/" in target_url:
            video_id = target_url.split("youtu.be/")[1].split("?")[0]
        else:
            print("지원하지 않는 유튜브 주소 형식입니다.")
            sys.exit(1)
            
        print("스크립트를 추출하는 중입니다...")
        
        video_title = get_youtube_title_alternative(target_url)
        script_text = fetch_transcript(video_id)
        
        safe_filename = "".join([c for c in video_title if c.isalnum() or c in [' ', '_', '-']]).strip()
        file_path = f"{safe_filename}.txt"
        
        with open(file_path, "w", encoding="utf-8") as file:
            file.write(f"영상 제목: {video_title}\n")
            file.write("=" * 50 + "\n\n")
            file.write(script_text)
            
        print(f"추출이 완료되었습니다. 결과 파일: {file_path}")
        
    except Exception as e:
        print(f"실행 중 오류가 발생했습니다: {e}")
