# Records a real bug reproduction to a .webm video. MAC1 and SSMS may be on different screens: every frame is taken from the window in front,
# on the screen where it is now, so the video follows the work from one screen to the other. --where only prints which screen each one is on. No install needed: it uses the ffmpeg of Playwright.
# Usage : python record_bug.py --bug e-20261223-041 --title "Drawer opens without permission" --out <folder> [--build 1.2.610] [--max 180]
# Stop  : create the file <folder>/<bug>.stop, or wait for --max seconds.
# Rules : only MAC1, SSMS and the Portal browser started for the test are recorded (--allow). While another window is in front,
#         no frame is taken, so private windows never get into the video. A caption band is added above the picture.
#         --selftest makes a short test video from drawn frames, without touching the screen.
import argparse, ctypes, ctypes.wintypes as w, glob, io, os, subprocess, sys, time
from PIL import Image, ImageDraw, ImageFont, ImageGrab

a = argparse.ArgumentParser()
a.add_argument('--bug'); a.add_argument('--title'); a.add_argument('--out'); a.add_argument('--where', action='store_true')
a.add_argument('--build', default='1.2.610'); a.add_argument('--max', type=int, default=180); a.add_argument('--fps', type=int, default=6)
a.add_argument('--allow', default='Minerets.Shop.MacOne,ssms'); a.add_argument('--selftest', action='store_true')
o = a.parse_args()
if not o.where and not (o.bug and o.title and o.out): a.error('--bug, --title and --out are needed')
u, k = ctypes.windll.user32, ctypes.windll.kernel32
try: ctypes.windll.shcore.SetProcessDpiAwareness(2)
except Exception: pass
ALLOW = [x.strip().lower() for x in o.allow.split(',')]
W, H, BAND = 1280, 720, 48

NAMES = {'minerets.shop.macone': 'MAC1', 'ssms': 'SSMS', 'msedge': 'Portal', 'chrome': 'Portal'}
class MI(ctypes.Structure): _fields_ = [('size', w.DWORD), ('mon', w.RECT), ('work', w.RECT), ('flags', w.DWORD)]
u.GetForegroundWindow.restype = u.GetAncestor.restype = w.HWND; u.GetAncestor.argtypes = [w.HWND, w.UINT]
u.MonitorFromWindow.restype = w.HANDLE; u.MonitorFromWindow.argtypes = [w.HWND, w.DWORD]; u.GetMonitorInfoW.argtypes = [w.HANDLE, ctypes.c_void_p]
u.GetWindowThreadProcessId.argtypes = [w.HWND, ctypes.c_void_p]; u.IsWindowVisible.argtypes = u.IsIconic.argtypes = [w.HWND]
k.OpenProcess.restype = w.HANDLE; k.CloseHandle.argtypes = [w.HANDLE]; k.QueryFullProcessImageNameW.argtypes = [w.HANDLE, w.DWORD, w.LPWSTR, ctypes.c_void_p]
ctypes.windll.dwmapi.DwmGetWindowAttribute.argtypes = [w.HWND, w.DWORD, ctypes.c_void_p, w.DWORD]

def program(hwnd):
    pid = w.DWORD(); u.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
    h = k.OpenProcess(0x1000, False, pid.value)
    if not h: return ''
    b = ctypes.create_unicode_buffer(520); n = w.DWORD(520)
    k.QueryFullProcessImageNameW(h, 0, b, ctypes.byref(n)); k.CloseHandle(h)
    return os.path.splitext(os.path.basename(b.value))[0].lower()

def place(hwnd):
    """Rectangle of the main window of hwnd, cut to its own screen, and the name of that screen."""
    root = u.GetAncestor(hwnd, 3) or hwnd  # a dialog belongs to its main window
    q = w.RECT(); ctypes.windll.dwmapi.DwmGetWindowAttribute(root, 9, ctypes.byref(q), ctypes.sizeof(q))
    m = MI(); m.size = ctypes.sizeof(m); u.GetMonitorInfoW(u.MonitorFromWindow(root, 2), ctypes.byref(m)); s = m.mon
    box = (max(q.left, s.left), max(q.top, s.top), min(q.right, s.right), min(q.bottom, s.bottom))
    return box, 'main screen' if m.flags & 1 else 'second screen'

def front():
    """(program, rectangle, screen) of the window in front when it may be recorded, else None."""
    h = u.GetForegroundWindow()
    if not h: return None
    name = program(h)
    if name not in ALLOW: return None
    box, scr = place(h)
    return (name, box, scr) if box[2] - box[0] > 200 and box[3] - box[1] > 150 else None

if o.where:
    def show(h, _):
        if u.IsWindowVisible(h) and u.GetAncestor(h, 3) == h:
            nm = program(h)
            if nm in ALLOW:
                box, scr = place(h)
                if u.IsIconic(h): print(f'{NAMES.get(nm, nm)}: minimised')
                elif box[2] - box[0] > 400: print(f'{NAMES.get(nm, nm)}: {scr}, {box}')
        return True
    u.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, w.HWND, w.LPARAM)(show), 0); sys.exit()

os.makedirs(o.out, exist_ok=True)
out = os.path.join(o.out, o.bug + '.webm'); stop = os.path.join(o.out, o.bug + '.stop')
if os.path.exists(out): sys.exit('A video of this bug exists already: ' + out)
if os.path.exists(stop): os.remove(stop)
ff = sorted(glob.glob(os.path.expandvars(r'%LOCALAPPDATA%\ms-playwright\ffmpeg-*\ffmpeg-win64.exe')))
if not ff: sys.exit('ffmpeg of Playwright was not found')
codec = 'libvpx-vp9' if 'libvpx-vp9' in subprocess.run([ff[-1], '-hide_banner', '-encoders'], capture_output=True, text=True).stdout else 'libvpx'
p = subprocess.Popen([ff[-1], '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-r', str(o.fps), '-i', 'pipe:0', '-an', '-c:v', codec, '-b:v', '450k', '-qmin', '4', '-qmax', '40', '-deadline', 'realtime', '-cpu-used', '6', '-r', str(o.fps), out], stdin=subprocess.PIPE)
big, small = ImageFont.truetype('segoeuib.ttf', 17), ImageFont.truetype('segoeui.ttf', 13)
t0, n, skipped, seen, where = time.time(), 0, 0, {}, ''
end = 4 if o.selftest else o.max
while time.time() - t0 < end and not os.path.exists(stop):
    t = time.time()
    if o.selftest:
        im = Image.new('RGB', (1920, 1080), 'white'); ImageDraw.Draw(im).rectangle((n * 40, 400, n * 40 + 200, 600), fill='#1550a8')
    else:
        im, f1 = None, front()
        if f1:
            try: im = ImageGrab.grab(f1[1], all_screens=True)
            except OSError: im = None
            if im is not None and front() != f1: im = None  # another window came in front meanwhile
        if im is not None:
            c = w.POINT(); u.GetCursorPos(ctypes.byref(c)); x, y = c.x - f1[1][0], c.y - f1[1][1]
            where = f'{NAMES.get(f1[0], f1[0])} on the {f1[2]}'; seen[where] = seen.get(where, 0) + 1
            if 0 <= x < im.width and 0 <= y < im.height:
                ImageDraw.Draw(im).ellipse((x - 16, y - 16, x + 16, y + 16), outline='#c8323a' if u.GetAsyncKeyState(1) & 0x8000 else '#f7b928', width=5)
    if im is None: skipped += 1
    else:
        f = Image.new('RGB', (W, H + BAND), '#1a2a4a'); z = min(W / im.width, H / im.height); im = im.resize((round(im.width * z), round(im.height * z))); f.paste(im, ((W - im.width) // 2, BAND + (H - im.height) // 2)); d = ImageDraw.Draw(f)
        d.text((10, 4), f'{o.bug}: {o.title}', font=big, fill='white')
        d.text((10, 27), time.strftime('%d/%m/%Y %H:%M:%S') + f' | Build {o.build} | QA - Company, branch Alshellah' + (' | TEST FRAMES' if o.selftest else ' | ' + where), font=small, fill='white')
        b = io.BytesIO(); f.save(b, 'JPEG', quality=88); p.stdin.write(b.getvalue()); n += 1
    time.sleep(max(0, 1 / o.fps - (time.time() - t)))
p.stdin.close(); p.wait()
if os.path.exists(stop): os.remove(stop)
size = os.path.getsize(out) / 1e6 if os.path.exists(out) else 0
if not n: os.path.exists(out) and os.remove(out); sys.exit('No frame was taken: the screen is locked or MAC1 was never in front')
if p.returncode or size == 0: sys.exit(f'The video failed, ffmpeg exit {p.returncode}')
print(f'{out} | {n} frames, about {n / o.fps:.0f} s, {size:.2f} MB, {skipped} frames skipped, recorded: {seen}')
