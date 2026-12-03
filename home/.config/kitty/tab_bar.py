# Full-width bottom tab bar: solid strip, accent block on the active tab, clock on the right.
from datetime import datetime

from kitty.boss import get_boss
from kitty.fast_data_types import Screen, add_timer
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_title

_timer = None


def _rgb(c):
    return (c.red << 16) | (c.green << 8) | c.blue


def _mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def _tick(_id):
    for tm in get_boss().all_tab_managers:
        tm.mark_tab_bar_dirty()


def draw_tab(draw_data: DrawData, screen: Screen, tab: TabBarData, before: int,
             max_title_length: int, index: int, is_last: bool, extra_data: ExtraData) -> int:
    global _timer
    if _timer is None:
        _timer = add_timer(_tick, 15.0, True)

    # strip colour: terminal bg nudged 8% toward fg so it reads as a bar
    bg = draw_data.default_bg
    fg = draw_data.inactive_fg
    strip = _mix((bg.red, bg.green, bg.blue), (fg.red, fg.green, fg.blue), 0.10)
    strip = as_rgb((strip[0] << 16) | (strip[1] << 8) | strip[2])

    if tab.is_active:
        screen.cursor.bg = as_rgb(_rgb(draw_data.active_bg))
        screen.cursor.fg = as_rgb(_rgb(draw_data.active_fg))
        screen.cursor.bold = True
    else:
        screen.cursor.bg = strip
        screen.cursor.fg = as_rgb(_rgb(draw_data.inactive_fg))
        screen.cursor.bold = False

    screen.draw(' ')
    draw_title(draw_data, screen, tab, index, max_title_length)
    screen.draw(' ')
    end = screen.cursor.x

    screen.cursor.bg = strip
    screen.cursor.bold = False
    screen.draw(' ')

    if is_last:
        clock = datetime.now().strftime('%H:%M') + ' '
        gap = screen.columns - screen.cursor.x - len(clock)
        if gap > 0:
            screen.draw(' ' * gap)
            screen.cursor.fg = as_rgb(_rgb(draw_data.inactive_fg))
            screen.draw(clock)
        else:
            screen.draw(' ' * max(0, screen.columns - screen.cursor.x))
    return end
