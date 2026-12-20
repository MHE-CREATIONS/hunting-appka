import json, os, sys, io
from PIL import Image, ImageDraw
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import ImageReader

SRC = sys.argv[1]; OUT = sys.argv[2]; FONTS = sys.argv[3]
pdfmetrics.registerFont(TTFont('Sans', f'{FONTS}/NotoSans-Regular.ttf'))
pdfmetrics.registerFont(TTFont('SansM', f'{FONTS}/NotoSans-Medium.ttf'))
pdfmetrics.registerFont(TTFont('SansB', f'{FONTS}/NotoSans-Bold.ttf'))
pdfmetrics.registerFont(TTFont('Serif', f'{FONTS}/NotoSerifDisplay-SemiBold.ttf'))

man = json.load(open(f'{SRC}/manifest.json'))
sceny = man['sceny']
MOTIVY = [('tmavy', 'Tmavý (výchozí)'), ('denni', 'Denní'), ('nocni', 'Noční červený')]
ZELENA = HexColor('#20392A'); KOST = HexColor('#FAF5EE'); OKR = HexColor('#CE9240'); OKRT = HexColor('#8A5A1C')
SEDA = HexColor('#4A5A4F')

PHONE = 300  # šířka telefonu v pt
GAP = 36; MARGIN = 48; NOTE_W = 300
PAGE_W = MARGIN*2 + PHONE*3 + GAP*2 + GAP + NOTE_W
SCALE = PHONE/360.0  # dp -> pt
FOLD = 780

def wrap(c, text, font, size, width):
    words = text.split(); lines=[]; cur=''
    for w in words:
        t = (cur+' '+w).strip()
        if c.stringWidth(t, font, size) <= width: cur = t
        else: lines.append(cur); cur = w
    if cur: lines.append(cur)
    return lines

def para(c, text, x, y, font='Sans', size=10.5, width=300, lead=None, color=SEDA):
    lead = lead or size*1.45
    c.setFont(font, size); c.setFillColor(color)
    for ln in wrap(c, text, font, size, width):
        c.drawString(x, y, ln); y -= lead
    return y

def img_reader(path, cache={}):
    im = Image.open(path).convert('RGB')
    w = 720; im = im.resize((w, round(im.height*w/im.width)), Image.LANCZOS)
    buf = io.BytesIO(); im.save(buf, 'JPEG', quality=90, optimize=True); buf.seek(0)
    return ImageReader(buf), im.height/2  # výška v dp

c = canvas.Canvas(OUT)
c.setTitle('HuntXP – návrh rozhraní k připomínkování'); c.setAuthor('HuntXP'); c.setSubject('UI export')

# ---------- titulní strana ----------
W, H = PAGE_W, 1000
c.setPageSize((W, H))
c.setFillColor(ZELENA); c.rect(0, 0, W, H, fill=1, stroke=0)
sym = os.path.join(os.path.dirname(FONTS), 'brand', 'symbol.png')
c.drawImage(ImageReader(sym), MARGIN, H-MARGIN-150, 150, 150, mask='auto')
c.setFillColor(KOST); c.setFont('Serif', 54); c.drawString(MARGIN, H-MARGIN-230, 'HuntXP')
c.setFont('Serif', 26); c.setFillColor(OKR); c.drawString(MARGIN, H-MARGIN-272, 'Návrh rozhraní mobilní aplikace k připomínkování')
y = H-MARGIN-320
txt = [
 'Kompletní export obrazovek aplikace v aktuálním vývojovém stavu (20. 12. 2026). Aplikace přebírá vizuální identitu MHE – Matthew\'s Hunting Experience (manuál v1.4).',
 f'Zařízení: {man["zarizeni"]}. Obrazovky jsou ve skutečné velikosti telefonu; dlouhé obrazovky jsou zachyceny po celé délce posuvu. Přerušovaná okrová čára označuje spodní okraj prvního pohledu (co je vidět bez posunutí).',
 'Každá obrazovka je ve třech motivech: Tmavý (výchozí), Denní (světlý) a Noční červený (záměrná výjimka ze značky: jen červená na černé, aby nekazila vidění ve tmě).',
 'Jak připomínkovat: komentáře pište přímo do PDF (poznámky v Acrobatu, Náhledu apod.) nebo do volného pole vpravo u každé obrazovky. Odkazujte číslem obrazovky a motivem, např. „06 Dnes / Denní“.',
]
for t in txt:
    y = para(c, t, MARGIN, y, size=14, width=900, color=KOST) - 10
y -= 10
c.setFont('SansB', 13); c.setFillColor(OKR); c.drawString(MARGIN, y, 'CO NÁHLEDY NEUKAZUJÍ PŘESNĚ'); y -= 24
for t in [
 'Mapa: mapový podklad je nahrazen jednoduchým schématem krajiny (v aplikaci je turistická mapa, ZTM ČÚZK nebo ortofoto). Ovládací prvky, hranice honitby a barvy bodů odpovídají aplikaci.',
 'Emoji siluety zvěře jsou vykreslené písmem Noto Color Emoji; na Samsungu vypadají podle emoji Samsungu.',
 'Údaje (honitba Bukový vrch, úlovky, doklady, počasí) jsou smyšlené ukázkové.',
 'Žlutočerně šrafovaný pruh (07 Záznam, 22 Doby lovu) je ladicí značka přetečení obsahu. Jde o známou chybu, opraví se ve vývoji; v aplikaci se obsah v tom místě ořízne.',
]:
    y = para(c, '•  '+t, MARGIN, y, size=12.5, width=1000, color=KOST) - 6
# barvy a písma
y -= 20
c.setFont('SansB', 13); c.setFillColor(OKR); c.drawString(MARGIN, y, 'BARVY A PÍSMA POUŽITÉ V APLIKACI'); y -= 18
sw = [('#20392A','Lesní zelená','manuál'),('#FAF5EE','Slonová kost','manuál'),('#CE9240','Zlatý oker','manuál, jen akcent'),
      ('#121F17','Pozadí tmavé','odvozeno'),('#2B4A37','Zvýrazněná plocha','odvozeno'),('#B9C2B5','Vedlejší text','odvozeno'),
      ('#8A5A1C','Oker tmavý','text na světlé'),('#F1EADF','Světlá plocha','odvozeno'),('#E8392C','Noční text','noční režim'),('#FF4A3B','Noční akcent','noční režim')]
x = MARGIN
for hx, n, p in sw:
    c.setFillColor(HexColor(hx)); c.setStrokeColor(HexColor('#5B6E60')); c.roundRect(x, y-60, 100, 56, 6, fill=1, stroke=1)
    c.setFillColor(KOST); c.setFont('SansM', 10); c.drawString(x, y-76, n); c.setFont('Sans', 9); c.setFillColor(HexColor('#B9C2B5'))
    c.drawString(x, y-89, f'{hx} · {p}')
    x += 116
y -= 125
c.setFillColor(KOST); c.setFont('Serif', 22); c.drawString(MARGIN, y, 'Noto Serif Display SemiBold – nadpisy')
c.setFont('Sans', 16); c.drawString(MARGIN+480, y, 'Noto Sans Regular / Medium / Bold – rozhraní')
c.setFont('Sans', 12); c.setFillColor(HexColor('#B9C2B5')); c.drawString(MARGIN, y-22, 'Inter Thin jen pro velká čísla od 48 px (teplota na obrazovce Dnes). Minimální dotykový cíl 56 dp (ovládání v rukavicích).')
c.showPage()

# ---------- přehled ----------
cols = 9; tw = (W - 2*MARGIN - (cols-1)*16)/cols; th = tw*780/360
rows = (len(sceny)+cols-1)//cols
H = MARGIN*2 + 70 + rows*(th+44)
c.setPageSize((W, H)); c.setFillColor(KOST); c.rect(0,0,W,H,fill=1,stroke=0)
c.setFillColor(ZELENA); c.setFont('Serif', 30); c.drawString(MARGIN, H-MARGIN-24, 'Přehled obrazovek')
c.setFont('Sans', 12); c.setFillColor(SEDA); c.drawString(MARGIN+290, H-MARGIN-20, 'motiv Tmavý, první pohled · číslo = strana s detailem')
for i, s in enumerate(sceny):
    r, k = divmod(i, cols)
    x = MARGIN + k*(tw+16); yt = H - MARGIN - 70 - r*(th+44)
    im = Image.open(f'{SRC}/tmavy/{s["id"]}.png').convert('RGB'); im = im.crop((0,0,1080,2340)).resize((360,780))
    b = io.BytesIO(); im.save(b,'JPEG',quality=85); b.seek(0)
    c.drawImage(ImageReader(b), x, yt-th, tw, th)
    c.setStrokeColor(HexColor('#D8CFBF')); c.rect(x, yt-th, tw, th, stroke=1, fill=0)
    c.setFillColor(OKRT); c.setFont('SansB', 10); c.drawString(x, yt-th-14, s['id'][:2])
    c.setFillColor(ZELENA); c.setFont('Sans', 9)
    nm = s['nazev']
    while c.stringWidth(nm,'Sans',9) > tw-18: nm = nm[:-2]+'…'
    c.drawString(x+16, yt-th-14, nm)
c.showPage()

# ---------- obrazovky ----------
for idx, s in enumerate(sceny):
    imgs = [img_reader(f'{SRC}/{m}/{s["id"]}.png') for m,_ in MOTIVY]
    hmax = max(h for _,h in imgs)*SCALE
    H = MARGIN*2 + 92 + hmax + 30
    c.setPageSize((W, H)); c.setFillColor(KOST); c.rect(0,0,W,H,fill=1,stroke=0)
    c.setFillColor(OKRT); c.setFont('SansB', 28); c.drawString(MARGIN, H-MARGIN-26, s['id'][:2])
    c.setFillColor(ZELENA); c.setFont('Serif', 28); c.drawString(MARGIN+48, H-MARGIN-26, s['nazev'])
    para(c, s['popis'], MARGIN+48, H-MARGIN-50, size=11.5, width=PHONE*3+GAP*2-48)
    top = H - MARGIN - 92
    for k, ((m, mn), (rd, hdp)) in enumerate(zip(MOTIVY, imgs)):
        x = MARGIN + k*(PHONE+GAP)
        c.setFillColor(SEDA); c.setFont('SansM', 11); c.drawString(x, top+8, mn)
        hh = hdp*SCALE
        c.drawImage(rd, x, top-hh, PHONE, hh)
        c.setStrokeColor(HexColor('#CFC6B6')); c.setLineWidth(0.8); c.rect(x, top-hh, PHONE, hh, stroke=1, fill=0)
        if hdp > FOLD + 5:
            yf = top - FOLD*SCALE
            c.setStrokeColor(OKR); c.setLineWidth(1.6); c.setDash(6,4); c.line(x-10, yf, x+PHONE+10, yf); c.setDash()
            c.setFillColor(OKRT); c.setFont('Sans', 8.5); c.drawRightString(x+PHONE+10, yf-11, 'konec 1. pohledu')
        c.linkURL  # noop
    # pole pro poznámky
    nx = MARGIN + 3*(PHONE+GAP)
    c.setFillColor(ZELENA); c.setFont('SansB', 12); c.drawString(nx, top+8, 'Připomínky')
    nh = min(hmax, 780*SCALE)
    c.setStrokeColor(HexColor('#CFC6B6')); c.setFillColor(HexColor('#FFFFFF'))
    c.roundRect(nx, top-nh, NOTE_W, nh, 8, fill=1, stroke=1)
    c.setStrokeColor(HexColor('#ECE5D8'))
    yy = top-36
    while yy > top-nh+10:
        c.line(nx+14, yy, nx+NOTE_W-14, yy); yy -= 28
    c.bookmarkPage(s['id']); c.addOutlineEntry(f'{s["id"][:2]} {s["nazev"]}', s['id'], level=0)
    c.setFillColor(SEDA); c.setFont('Sans', 9); c.drawRightString(W-MARGIN, MARGIN-20, f'HuntXP · návrh rozhraní · 20. 12. 2026 · strana {idx+3}')
    c.showPage()
c.save()
print('ok', OUT, os.path.getsize(OUT)//1024, 'kB')
