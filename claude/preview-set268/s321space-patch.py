# set 321 note 310: one spacing pattern on the whole shop screen (owner A2 = M12 G12 S6 P8 · B2 plate centred · C2 bench centred
# between round box and Fight). Usage: python s321space-patch.py <g286>  (after s321hud5; needs s321space_block.gd.txt beside it)
import sys, os, shutil
g = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))


def patch(rel, pairs, append=None):
    p = os.path.join(g, rel)
    s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:60])
        s = s.replace(old, new)
    if append:
        s = s.rstrip('\n') + '\n' + append
    shutil.copy(p, p + '.s321space')
    open(p, 'w', encoding='utf-8').write(s)


blk = open(os.path.join(here, 's321space_block.gd.txt'), encoding='utf-8').read().replace('    ', '\t')
patch('scripts/ui/prep.gd', [
    ('\tx += tw + 9.0\n', '\tx += tw + (5.1 if _sp321() else 9.0)   # set 321 note 310: G 12 split round the divider\n'),
    ('\tx += 10.0\n\t_mv299(wc,', '\tx += 5.5 if _sp321() else 10.0\n\t_mv299(wc,'),
    ('\tx += ww + 12.0\n', '\tx += ww + (9.1 if _sp321() else 12.0)\n'),
    ('\ttribe_btn.global_position = Vector2(14.0, odds_btn.get_global_rect().end.y + 14.0)\n',
     '\ttribe_btn.global_position = Vector2(14.0, odds_btn.get_global_rect().end.y + 14.0)\n\t_space321()   # set 321 note 310\n'),
], blk)
patch('scripts/ui/r43.gd', [
    ('.grow_individual(9, 7, 9, 7)', '.grow_individual(9.7, 10, 9.7, 9.6) if OS.get_environment("S321SPACE") != "0" else Rect2(bn.global_position - ci.global_position, bn.size).grow_individual(9, 7, 9, 7)'),
    ('var c := Vector2(inr.position.x + inr.size.x * 0.31,', 'var c := Vector2(inr.position.x + inr.size.x * 0.31 + (5.8 if OS.get_environment("S321SPACE") != "0" else 0.0),'),
])
patch('scripts/ui/s299_prep.gd', [
    ('plate(self, ub.grow_individual(8, 4, 8, _inset() - 1.5), 8.0, false, 0.9)',
     'plate(self, ub.grow_individual(10.0, 6.1, 4.1, _inset() + 2.9) if OS.get_environment("S321SPACE") != "0" else ub.grow_individual(8, 4, 8, _inset() - 1.5), 8.0, false, 0.9)   # set 321 note 310: P 8 round cards + left column'),
])
print('ok')
