# Trainee guide: how to change it

The guide is made from the text files in this folder. The PDF files are results: change the text here, then build again.

| What you want to change | File |
|---|---|
| Version number, date and list of changes | version.py |
| Chapters 1 to 4 | part1.py |
| Chapters 5 and 6 | part2.py |
| Chapters 7 to 12 | part3.py |
| Chapters 13 to 17, A, B, C | part4.py |
| Chapters 18 and 19 (exercises, one page for every day) | part5.py |
| Cover, contents, journey | build_guide.py |
| Arabic texts | ar.json (key is the English text) |
| Pictures | img |
| Layout and colours | lib.py, ar.css |

## Add a new feature

1. Check the feature on the screen in QA. Mark it as Checked on the screen, By design or Planned.
2. Write it in the chapter where the trainee needs it. Take a real picture without passwords or private data.
3. Check these places too: the list of all screens (A), the list of settings (B), the links between the applications (14), the problems (16), the exercises (18) and the page for every day (19).
4. Add one line to CHANGES in version.py and raise VERSION. The PDF of the earlier version stays.
5. Run `python build_guide.py en`.
6. Run `python build_guide.py ar`. It writes the texts without Arabic to ar_missing.json. Copy that file to units.json, write a text file with lines `number|Arabic`, run `python ar_import.py units.json <file>`, then build Arabic again until it shows 0.
7. Run `python check.py <pdf>` and `python sheets.py <pdf> <output prefix>`, and look at every page.
8. Run `python build_web.py` and publish the folder web to the same link.
Web page: https://claude.ai/artifact/EqhtXR9XjHY6pfFfWukCDs
