# 411zzd: (1) nothing sticks to the caster of a lightning, (4) cleanse = the shape of the heal in silver white. Reads bak-411zzc, writes g.
import re
B='D:/GitHub/automon-scratch/s411fx/bak-411zzc/'; G='D:/GitHub/automon-scratch/s411fx/g/scripts/ui/'
def one(s,a,b):
    assert s.count(a)==1,(s.count(a),a); return s.replace(a,b)
s=open(B+'attack_fx.gd',encoding='utf-8',newline='').read(); nl='\r\n' if '\r\n' in s else '\n'
s=one(s,'\t\t\t\t_charge(f, h)'+nl,'')
i=s.index('func _charge('); j=s.index('func _curl('); s=s[:i]+s[j:]
open(G+'attack_fx.gd','w',encoding='utf-8',newline='').write(s)
s=open(B+'afx_buf.gd',encoding='utf-8',newline='').read()
s=one(s,'"clean": Color.WHITE}','"clean": Color(0.72, 0.84, 1.0)}')
s=one(s,'if kind == "clean": return Color(0.46, 0.49, 0.58) # white has no hue: a cool grey','if kind == "clean": return Color(0.20, 0.27, 0.44) # 411zzd: silver white with a grey-blue edge')
s=one(s,'if f["kind"] == "heal":','if f["kind"] in ["heal", "clean"]: # 411zzd (owner): cleanse = the shape of the heal in silver white')
s=one(s,'smoothstep(0.75, 1.0, q) * (0.0 if heal else 1.0))','smoothstep(0.75, 1.0, q) * (0.0 if heal else 1.0))'+nl+'\t\tif f["kind"] == "clean" and i % 3 == 0: c = o["deep"].lerp(o["col"], 0.35) # 411zzd: white alone sinks into the light ground')
s=one(s,'heal = light flows into the body, a ring climbs from the feet to the head (owner\'s pick);','heal and cleanse (411zzd) = light flows into the body, a ring climbs from the feet to the head (owner\'s pick);')
open(G+'afx_buf.gd','w',encoding='utf-8',newline='').write(s)
# the edge of the cleanse (turn 3), the heal keeps turn 2
s=open(G+'afx_buf.gd',encoding='utf-8',newline='').read()
a='a = clamp(v * 0.84 + glow * 0.34, 0.0, 1.0) * off * foot_ * far_;'
s=one(s,a,a+nl+'\t\t\tif (turn > 2.5) { float e = exp(-pow((abs(d) - 1.75) / 0.62, 2.0)) * 0.80 * w0 * off * foot_ * far_; c = mix(c, deep, e); a = mix(a, 1.0, e); } // 411zzd: dark edge above and below the ring')
a='c = ramp(clamp(heat, 0.0, 1.0)) * v + mix(col, vec3(1.0), 0.35) * pool * 0.8; a = clamp(v * 0.80 + pool * 0.42, 0.0, 1.0);'
s=one(s,'heat = 0.6; pool *=','heat = turn > 2.5 ? mix(0.05, 0.95, smoothstep(0.25, 0.60, v)) : 0.6; pool *=')
i=s.index('in ["heal", "clean"]'); t=s[i:]; assert t.count('"turn": 2.0')==2
s=s[:i]+t.replace('"turn": 2.0','"turn": 3.0 if f["kind"] == "clean" else 2.0')
open(G+'afx_buf.gd','w',encoding='utf-8',newline='').write(s)
# (2 + 3) the looks to pick from; pick = 0 plays the old ones
s=open(B+'afx_tick.gd',encoding='utf-8',newline='').read()
s=one(s,'if f["kind"] == "bolt": _bolt(fx, f, v, h)','if pick > 0 and f["kind"] == "bolt": _bolt2(fx, f, v, h)'+nl+'\telif pick > 0: _fire2(fx, f, h)'+nl+'\telif f["kind"] == "bolt": _bolt(fx, f, v, h)')
s=one(s,'\tglow *= left(f)'+nl,'\tglow *= left(f)'+nl+'\tif pick >= 6: glow *= float(SOFT[pick - 6]["tint"]) # 411zze'+nl)
s=s.rstrip()+nl+open('D:/GitHub/automon-scratch/s411fx/tick_opts.gdpart',encoding='utf-8').read().replace('\r\n','\n').replace('\n',nl)
open(G+'afx_tick.gd','w',encoding='utf-8',newline='').write(s)
print('ok')
