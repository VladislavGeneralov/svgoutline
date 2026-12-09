# svgoutline

A mobile web tool. Load a photo from the gallery or take one with the camera, pick a color with the pipette, then the tool builds a mask, cleans it up and traces it into an SVG outline you can download. Everything is in one file, `index.html`. No dependencies, no build step.

- **Live:** https://ellectroniqa.com/svgoutline/
- **Run locally:** `start.bat` serves http://localhost:8091 (python http.server). From a phone on the same Wi-Fi, open `http://<PC IP>:8091`. The camera works over plain http because it goes through `<input capture>`.
- **Settings** persist in localStorage under the key `outliner.v1`. Keep that name, or saved settings reset.

## For contributors (start here)
This file is read by Claude Code for both the owner (Vlad) and outside contributors.
- **Read first:** "UI decisions", "Pipeline", "Status / ideas" below, then `index.html`.
- **Skip:** "Publishing (owner only)" and "Origin". They describe Vlad's PC and site repo: paths like `Desktop\coding\...`, `Downloads\...`, `klaminweb\README.md`, `SCDJ\dj-booth.html`. None of that is in this repo. The rules those files define are already copied into "UI decisions".
- **Run it:** `start.bat` on Windows. Anywhere else: `python -m http.server 8091` in the repo folder, then open http://localhost:8091. To test on a phone, open `http://<PC IP>:8091` from the same Wi-Fi.
- **Ground rules:**
  - Keep it one file, `index.html`. No dependencies, no build step, no frameworks.
  - Mobile first. Test on a real phone, both iOS Safari and Android Chrome if possible. The in-app browser download path matters too (see "Download in in-app browsers").
  - Keep the black-and-white UI and the existing controls. Ask before adding tabs or decoration.
  - UI labels are Russian. Keep them in Russian.
  - Keep the localStorage key `outliner.v1`. If the settings shape changes, migrate old values; don't rename the key.
- **How to send changes:** fork the repo, branch, open a pull request to `main`. Don't push to `main` directly. Describe in the PR what you tested and on which devices.
- **Deploy:** contributors don't deploy. The live page at ellectroniqa.com updates only when Vlad copies a merged `index.html` to the site.

## Publishing (owner only)
- **Source repo (public, created 2026-12-09):** https://github.com/VladislavGeneralov/svgoutline, branch `main`. It is the source of truth. The site copy below is a manual snapshot: after merging changes here, copy `index.html` to the site and push.
- **Where the site copy lives:** `Desktop\coding\site\svgoutline\index.html`.
  - Repo: `VladislavGeneralov/linkpage`, branch `master`.
  - Hosting: GitHub Pages, CNAME `ellectroniqa.com`.
  - The page is listed in the site's `sitemap.xml`.
- **Workflow:** edit here, copy `index.html` to `site\svgoutline\`, commit only that file, push.
  - Push only when Vlad says to publish.
  - The site repo has unrelated untracked files (onlyseq/, start.bat, …). Don't add them.
- **First publish:** 2026-11-11, commit `c8fcf06`.
- **Missing vs. SCDJ / klmn / webloooper:** the credit line with the small "i" bio card. Offered, not requested yet.

## Origin (owner's history, paths are on Vlad's PC)
- **2026-11-06, session `6de50cf9-d734-482e-b211-7402938fc75b`.** It was opened by mistake in the `tropicalgame` folder; its title is "Файл IMG_9989 в загрузках".
  - Input: Vlad's maple-leaf photo `Downloads\IMG_9989.HEIC`.
  - Processing: Python + OpenCV + potrace, working files in `Desktop\coding\tmp_img9989\work\`.
  - Output: `Downloads\IMG_9989_outline.svg`, a closed black 1px outer outline of the green band plus the yellow area inside it.
  - Vlad wrote only two prompts and made no corrections.
- **That SVG was copied to `Desktop\coding\leafgen\research\target_outline.svg`.** The same session then researched algorithms for a parametric leaf-shape generator; the results are in `leafgen\research\REPORT.md`.
- **2026-11-11, this session.** The tool was built from that pipeline and generalized: a pipette replaces the hard-coded green. It started as `coding\outliner` and was renamed to `svgoutline` to match the URL.

## UI decisions (Vlad)
- **Mobile first.** Rules come from two places:
  - `klaminweb\README.md`:
    - Tokens are defined in `:root` and read by JS via getComputedStyle.
    - Flat style, no gradients.
    - Small, light text.
    - Round buttons with a caption underneath.
    - Height from `100svh`; on desktop, a 480px phone column.
    - Controls at the bottom.
  - `SCDJ\dj-booth.html`: the lockdown of zoom, gestures, text selection, long-press and pull-to-refresh, in CSS and JS.
- **Preview** fills the screen. Above it sits the Фото/Превью toggle: horizontal, with Фото on the left.
- **Five bottom tabs, icons approved:** Цвет (pipette), Форма (outline with filled inside), Чистка (broom), Кривые (bezier with handles), Вывод (document).
  - A settings panel sits between the preview and the tabs. It must never cover the preview; the preview shrinks instead.
  - Tapping the same tab again closes its panel.
- **The whole UI is black and white, minimal.**
  - Slider: black track, grey border, white rectangular knob.
  - Segmented control: the selected option is white with black text.
  - Open tab: white border and white icon.
  - The only color is magenta `--hit`: the mask tint and the contour over the photo. It was kept because grey or white is invisible on photos. Switching it to white was offered; no answer yet.

## Pipeline (`index.html`)
1. **`prepWork`:** builds the full grid (`S.res`, 800–2400px) and a coarse 800px draft grid.
   - The photo is kept only as a canvas copy of at most 2400px; the full decode is dropped.
2. **`stageA`, color mask:**
   - HSV hue tolerance plus saturation and brightness limits.
   - Hysteresis ("Подхват тонких мест"): weak pixels are kept only where they connect to strong ones.
   - Optional second color.
   - A grey pick switches to matching by brightness.
3. **`stageB`, cleanup:**
   - `closeMask`, with the grid padded by empty pixels so shapes don't stick to the photo edge.
   - Box-blur smoothing.
   - Keep the largest shape, or drop shapes below a minimum area.
   - Fill holes.
4. **`stageC`, tracing:**
   - `traceLoops` walks pixel edges. Outer loops have area > 0, holes < 0. At a saddle the walk turns left, which gives 8-connectivity.
   - Then RDP simplification.
   - Then Catmull-Rom Beziers, with handles clamped to 1/3 of their segment.
5. **`stageD`, output geometry:**
   - Canvas "Как фото" or "По контуру" with padding, plus half the stroke width.
   - Units px or mm.
   - The same path feeds both the preview and the SVG; fill-rule is `nonzero`.
- **Draft grid while dragging:** a slider or the pipette computes on the 800 grid; on pointerup/change one full-resolution pass runs.
- **Scale:** radius-type parameters are given at a 1000px reference and scaled with `K()`.

## Opus review, 2026-11-11: all 10 findings fixed
1. Bezier overshoot and loops: handles clamped.
2. Closing glued shapes to the photo edge: padded grid.
3. evenodd turned an island into a hole: switched to nonzero.
4. iOS download: blob URL now revoked after 60s, not 4s.
5. Canvas memory on iOS: old canvases freed, no full-size photo kept.
6. Slider stalls: draft grid while dragging.
7. `run()` had no try/catch; a failure now shows "не хватило памяти".
8. Two photos picked quickly: load token, the last pick wins.
9. Pipette: `floor`, and the rect is re-read on pointerdown.
10. "По контуру" with pad=0 clipped the stroke: bbox grows by half the stroke.

## Download in in-app browsers (2026-11-11)
- A friend opened the link inside Telegram: "Скачать" only produced a `blob:` link, no file. In-app browsers ignore `<a download>` on blob URLs.
- Fix: on iOS and in in-app browsers (`; wv)` / Telegram / FBAN / Instagram / VK UA, or iOS without `Safari/`), the file goes through `navigator.share` (share sheet → "Save to Files"). If share is unavailable, the SVG is copied to the clipboard and a hint says to open the page in Chrome/Safari. Regular desktop/Android browsers keep the blob download.

## SVG + PNG buttons (2026-12-09)
- Sharing an SVG from iOS Safari straight into Telegram arrives as text (Telegram treats SVG/XML as text). Vlad chose: keep SVG → "Сохранить в Файлы", add PNG → "Сохранить изображение" (camera roll).
- Top bar: "Скачать" renamed "SVG", new "PNG" button next to it; `#top` gap 12→8px so the status keeps 71px at 375px width.
- `pngBlob()`: same `OUT.path`, white background (a transparent PNG with a black line vanishes in dark-mode Photos), px output at 1:1, mm output at 2048px long side, capped at 4096px / 16 MP for iOS. Built with sync `toDataURL` so `navigator.share` stays inside the tap's user activation.
- `give(blob, name, text)`: shared share/download path for both buttons.
- Tested in desktop Chrome on a synthetic image (both downloads, line/fill/mm PNG). **Not yet tested on an iPhone.**

## Status / ideas
- **Untested:** the review fixes haven't been checked in a browser or on a real phone.
- **Possible next steps:** pinch-zoom in the preview; moving the pipeline into a Web Worker; the credit line + "i" card.
