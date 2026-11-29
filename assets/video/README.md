# YouTube video / Vídeo do YouTube

The Farol video is the YouTube tour of the hub (below). The 60-second promo video was removed in 3.35.
It uses the same look as the CurseForge images — drawings of the add-on's windows, not in-game footage, with the
"Illustration · Ilustração" label — and generic names (no Blizzard characters, places or items). Requires Python 3,
Node.js with Playwright (Chromium) and `ffmpeg`. `record.js` renders every frame of `youtube.html` with Playwright
and pipes it to `ffmpeg` (H.264, `yuv420p`, `+faststart`); the same `t` always gives the same frame.
When a hub screen changes in the add-on, update the CurseForge image: the video uses the same drawings.

O vídeo do Farol é o passeio pela Central no YouTube (abaixo); o vídeo de 60 segundos foi retirado na 3.35. Mesmo
estilo das imagens do CurseForge (ilustração, selo "Illustration · Ilustração", nomes genéricos). Ao mudar uma tela da
Central, atualize a imagem do CurseForge: o vídeo usa os mesmos desenhos.

## YouTube video (~2.5 min, narrated) / Vídeo do YouTube (~2,5 min, narrado)

Since 3.35 it is a tour of the **Farol hub**: 12 scenes (intro, "almost everything starts off", how to open the hub,
Home, Professions and Characters, Goals and Completed quests, Tasks/Notes/Kept items, Dungeons and the combat log,
Loot/Alarms/Warnings, Settings, size and simple style, closing). Each scene shows one hub screen, drawn by
`assets/curseforge/make_pages.py` (the same drawings as the CurseForge images, each with its own CSS scoped to the
scene), with a cursor, clicks that tick boxes, highlights, pop-ups and an "OFF by default" badge where the player has to
turn something on (`LAYERS` and `ACTS` in `youtube.py`, times as a fraction of the scene; `youtube.js` draws frame t).
One narration paragraph per scene (`youtube_script.txt`, generated from `SCENES` in `youtube.py`), with YouTube
subtitles in English and Portuguese (`NARRATION_PT`: one Portuguese sentence for each English one).
The narration audio is not versioned; `youtube_timing.json` keeps where each paragraph is in it and how long each
scene lasts.

Free, local narration with [Piper](https://github.com/rhasspy/piper) (`pip install piper-tts`; voice
`voice-en-us-ryan-high.tar.gz` from the Piper GitHub releases):

```
python3 assets/video/youtube_audio.py piper en-us-ryan-high.onnx narration.mp3   # audio + youtube_timing.json
python3 assets/video/youtube.py                                                 # writes youtube.html
node assets/video/record.js video youtube-silent.mp4
python3 assets/video/youtube_audio.py mix narration.mp3 youtube-silent.mp4 farol-youtube.mp4
python3 assets/video/youtube_audio.py subs narration.mp3                         # farol-youtube.en.srt / .pt-BR.srt
```

With an audio from another source (e.g. ElevenLabs, one take for the whole script), use
`youtube_audio.py prepare narration.mp3 <end1,...,end20>` (where each paragraph ends) instead of `piper`.
Upload the two `.srt` files on YouTube (Subtitles → Add language → Upload file, "With timing").

Desde a 3.35 é um passeio pela **Central do Farol** em 12 cenas, destacando o que vem desligado e onde ligar; um
parágrafo de narração por cena, com legendas do YouTube em inglês e português. O áudio não é versionado;
`youtube_timing.json` guarda onde está cada parágrafo e a duração de cada cena. Narração gratuita e local com o Piper
(comandos acima); as legendas `.srt` sobem no YouTube em Legendas → Adicionar idioma → Enviar arquivo ("Com tempo").
