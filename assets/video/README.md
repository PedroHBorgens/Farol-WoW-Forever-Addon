# YouTube video / Vídeo do YouTube

There are three Farol videos on YouTube: the tour of the hub (3.35, `youtube.py`), the tour of the **modern hub**
and everything added after it (3.59, `modern.py`) and **what is new from 3.60 to 3.65** (`news.py`, below). The
60-second promo video was removed in 3.35.
It uses the same look as the CurseForge images — drawings of the add-on's windows, not in-game footage, with the
"Illustration · Ilustração" label — and generic names (no Blizzard characters, places or items). Requires Python 3,
Node.js with Playwright (Chromium) and `ffmpeg`. `record.js` renders every frame of `youtube.html` with Playwright
and pipes it to `ffmpeg` (H.264, `yuv420p`, `+faststart`); the same `t` always gives the same frame.
When a hub screen changes in the add-on, update the CurseForge image: the video uses the same drawings.

São três vídeos do Farol no YouTube: o passeio pela Central (3.35, `youtube.py`), o da **Central moderna** com
tudo o que veio depois (3.59, `modern.py`) e o das **novidades da 3.60 à 3.65** (`news.py`, abaixo); o vídeo de 60
segundos foi retirado na 3.35. Mesmo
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

## Modern hub video (~2.7 min, narrated) / Vídeo da Central moderna (~2,7 min, narrado)

`modern.py` uses the same engine (`youtube.js`, `record.js`, `youtube_audio.py`) with 13 scenes: intro, the modern hub
(drag the corner: Home in 2, 3 and 4 columns), Getting started, Search, Where is the item, Recipes and materials,
Mail, Reputations, Timeline, forgetting a character, the friendlier Settings, the collapsed sidebar and "lighter",
closing. The screens are drawn in the modern hub style of `assets/curseforge/make_newlook.py` (images 37/38), not with
the classic hub drawings. `youtube.js` also flips switches (`.tg` inside a `data-tg` row) when the cursor clicks and
types text (`type` + `into` actions). `FAROL_VIDEO=modern` makes `youtube_audio.py` use `modern.py`,
`modern_timing.json` and `farol-modern.*.srt`:

```
FAROL_VIDEO=modern python3 assets/video/youtube_audio.py piper en-us-ryan-high.onnx narration.mp3
python3 assets/video/modern.py                                                 # writes modern.html
PAGE=modern.html node assets/video/record.js video modern-silent.mp4
FAROL_VIDEO=modern python3 assets/video/youtube_audio.py mix narration.mp3 modern-silent.mp4 farol-modern.mp4
FAROL_VIDEO=modern python3 assets/video/youtube_audio.py subs narration.mp3   # farol-modern.en.srt / .pt-BR.srt
```

Mesmo motor e mesma voz; 13 cenas com a Central moderna e as funções da 3.36 à 3.59, desenhadas no estilo das imagens
37/38. `FAROL_VIDEO=modern` troca o roteiro, o tempo das cenas e o nome das legendas. Um teste do `test_toc.lua` confere
que cada cena tem narração em PT, tempo mínimo, desenho e ações, e que o `modern_script.txt` está atualizado.

## What is new, 3.60–3.65 (~2 min, narrated) / Novidades da 3.60 à 3.65 (~2 min, narrado)

`news.py` reuses the modern hub video: it imports `modern.py` (importing writes nothing) for the drawings and calls
`modern.render("news", ...)`. 8 scenes: intro, Your week, Shopping list, Who to play next, Personal records, Weekly
checklist, `/farol diag measure` and the lighter Farol, closing. The Home cards and the chat answers are enlarged
next to each other so they can be read in the video. `FAROL_VIDEO=news` makes `youtube_audio.py` use `news.py`,
`news_timing.json` and `farol-news.*.srt`:

```
FAROL_VIDEO=news python3 assets/video/youtube_audio.py piper en-us-ryan-high.onnx narration.mp3
python3 assets/video/news.py                                                   # writes news.html
PAGE=news.html node assets/video/record.js video news-silent.mp4
FAROL_VIDEO=news python3 assets/video/youtube_audio.py mix narration.mp3 news-silent.mp4 farol-news.mp4
FAROL_VIDEO=news python3 assets/video/youtube_audio.py subs narration.mp3     # farol-news.en.srt / .pt-BR.srt
```

Mesmo motor, mesma voz e o mesmo estilo da Central moderna; 8 cenas com Sua semana, Lista de compras, Quem jogar
agora, Recordes pessoais, Checklist da semana e a medição (`/farol diagnostico medir`). O `news.py` importa o
`modern.py` (importar não grava nada) e chama `modern.render("news", ...)`. O mesmo teste do `test_toc.lua` confere as
cenas dos dois vídeos.
