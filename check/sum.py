import json,glob,collections
T=collections.defaultdict(collections.Counter)
for f in glob.glob('*.out'):
  for k,v in json.load(open(f)).items(): T[k].update(v)
n=T['C']['n']; print(dict(T['C']))
pc=lambda x:f'{100*x/n:.2f}%'
for k in('procs','ext'):
  d=sorted((int(a),b) for a,b in T[k].items()); s=0; out=[]
  for a,b in d:
    s+=b; out.append(f'{a}:{100*b/n:.1f}({100*s/n:.0f})')
  print(k,' '.join(out),'mean',sum(a*b for a,b in d)/n)
f=T['feat']
print('FEAT',', '.join(f'{k} {pc(v)}' for k,v in f.most_common() if k[1]!=':'))
print('VARS',', '.join(f'{k} {pc(v)}' for k,v in f.most_common() if k[:2]=='v:'))
print('BUILTINS',', '.join(f'{k[2:]} {pc(v)}' for k,v in f.most_common() if k[:2]=='b:'))
print('EXT in % of commands',', '.join(f'{k[2:]} {pc(v)}' for k,v in f.most_common(75) if k[:2]=='x:'))
e=sum(T['cmds'].values()); print('EXT share of all program starts',', '.join(f'{k} {100*v/e:.1f}' for k,v in T['cmds'].most_common(30)))
print('OPTS',T['opts'].most_common(12))
s=0
for k,v in T['shapes'].most_common(45): s+=v; print(f'{v:6d} {100*v/n:5.2f} {100*s/n:5.1f}  {k}')
