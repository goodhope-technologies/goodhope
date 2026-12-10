"""Puts the release build's store screenshots into questhold/index.html.

Each screenshot slot in the page sits between <!--shot:NAME--> and <!--/shot:NAME--> (NAME is the store shot's file name
without .png, e.g. 00_friends_table, 02_shake_roll; data-alt and data-cap on the slot give the alt text and caption).
This converts <shots_dir>/NAME.png to questhold/img/shots/NAME_540.webp and NAME_1080.webp and replaces the slot with
the picture (the markers stay, so a later run with newer shots replaces them again). A slot whose PNG is missing is
left as it is and reported.

    python -I tools/place_shots.py <shots_dir>       e.g. C:/Users/chris/qh/out/store_listing/<commit>/play/en
    python -I tools/place_shots.py <shots_dir> --check   report only, change nothing

Use the Play phone shots (play/en, 1080 x 1920) from the final release candidate, after looking at every PNG.
Needs Pillow. Commits nothing.
"""
import html
import os
import re
import sys

from PIL import Image

SITE = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
PAGE = os.path.join(SITE, 'questhold', 'index.html')
OUT = os.path.join(SITE, 'questhold', 'img', 'shots')
SLOT = re.compile(r'<!--shot:(?P<name>[\w-]+)-->\n(?P<body>.*?)<!--/shot:(?P=name)-->\n', re.S)


def attr(body, key):
    m = re.search(key + r'="([^"]*)"', body)
    if not m:
        sys.exit(f'place_shots: a slot has no {key}')
    return html.unescape(m.group(1))


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    src, check = sys.argv[1], '--check' in sys.argv
    page = open(PAGE, encoding='utf-8').read()
    slots = list(SLOT.finditer(page))
    if not slots:
        print('place_shots: no slots left in the page')
        return
    os.makedirs(OUT, exist_ok=True)
    done, left = [], []
    for m in slots:
        name, body = m.group('name'), m.group('body')
        png = os.path.join(src, name + '.png')
        if not os.path.isfile(png):
            left.append(name)
            continue
        im = Image.open(png).convert('RGB')
        w, h = im.size
        if h <= w:
            sys.exit(f'place_shots: {png} is not a portrait phone shot ({w}x{h})')
        if check:
            done.append(name)
            continue
        sizes = []
        for target in (540, 1080):
            tw = min(target, w)
            th = round(h * tw / w)
            im.resize((tw, th), Image.LANCZOS).save(os.path.join(OUT, f'{name}_{target}.webp'), quality=80, method=6)
            sizes.append((target, tw, th))
        alt, cap = html.escape(attr(body, 'data-alt')), html.escape(attr(body, 'data-cap'))
        _, w1, h1 = sizes[1]
        pic = (f'<!--shot:{name}-->\n'
               f'    <figure class="device" data-shot="{name}" data-alt="{alt}" data-cap="{cap}">\n'
               f'      <img src="img/shots/{name}_540.webp" srcset="img/shots/{name}_540.webp 540w, img/shots/{name}_1080.webp 1080w" '
               f'sizes="(max-width:900px) 300px, 320px" width="{w1}" height="{h1}" loading="lazy" alt="{alt}">\n'
               f'      <figcaption>{cap}</figcaption>\n'
               f'    </figure>\n'
               f'<!--/shot:{name}-->\n')
        page = page.replace(m.group(0), pic)
        done.append(name)
    if not check:
        open(PAGE, 'w', encoding='utf-8', newline='\n').write(page)
    print(('would place: ' if check else 'placed: ') + (', '.join(done) or 'none'))
    if left:
        print('no PNG for (slot left as it is): ' + ', '.join(left))


if __name__ == '__main__':
    main()
