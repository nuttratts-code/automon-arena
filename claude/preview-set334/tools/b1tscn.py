# set 334: shop chips -> B1 (dark plate + 12x12 pixel icon over the left edge). Owner resizes in the editor afterwards.
import re
p='scenes/s333_parts/p1_shop.tscn'
s=open(p,encoding='utf-8').read()
assert 'px12_hp' not in s
ext=['[ext_resource type="Texture2D" path="res://data/ui_icons/px12_%s.png" id="95_px_%s"]'%(k,k) for k in ('hp','atk','armor')]
i=s.index('[sub_resource'); s=s[:i]+'\n'.join(ext)+'\n\n'+s[i:]
# stylebox: dark plate + small hard shadow, no left margin (spacer holds the icon room)
def sb(m):
    b=m.group(0)
    b=re.sub(r'content_margin_left = [\d.]+','content_margin_left = 0.0',b)
    b=re.sub(r'bg_color = Color\([^)]*\)','bg_color = Color(0.102, 0.133, 0.165, 1)\nshadow_color = Color(0, 0, 0, 0.45)\nshadow_size = 1\nshadow_offset = Vector2(1, 1)',b)
    return b
s=re.sub(r'\[sub_resource type="StyleBoxFlat" id="SB_chip_[a-z]+"\][^\[]*',sb,s)
blocks=re.split(r'\n(?=\[)',s); out=[]; skip=False; n=[0]
for b in blocks:
    m=re.match(r'\[node name="Icon" type="TextureRect" parent="([^"]+/Chip_([a-z]+)/In)" unique_id=(\d+)\]',b)
    if m:
        par,k,uid=m.groups()
        if k not in ('hp','atk','armor'):
            out.append(b); continue
        out.append('\n'.join(['[node name="IconBox" type="Control" parent="%s" unique_id=%s]'%(par,uid),
            'custom_minimum_size = Vector2(7, 0)','layout_mode = 2','mouse_filter = 2','metadata/_edit_lock_ = true','']))
        n[0]+=1
        out.append('\n'.join(['[node name="Icon" type="TextureRect" parent="%s/IconBox" unique_id=%d]'%(par,1334100000+n[0]),
            'texture_filter = 1','layout_mode = 0','offset_left = -5.0','offset_top = -2.5','offset_right = 6.0','offset_bottom = 8.5',
            'mouse_filter = 2','texture = ExtResource("95_px_%s")'%k,'expand_mode = 1','stretch_mode = 5','']))
        continue
    if re.match(r'\[node name="Fill" type="TextureRect" parent="[^"]+/Chip_[a-z]+/In/Icon"',b):
        continue
    out.append(b)
s='\n'.join(out)
open(p,'w',encoding='utf-8',newline='\n').write(s if s.endswith('\n') else s+'\n')
print('icons',n[0],'leftover Fill',s.count('/In/Icon"'))
