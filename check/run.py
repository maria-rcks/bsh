# run.py FILE RUNS K/M|ablation [trace] : bash beside the best case. Needs a home in /home/user/h with the agent's start-up files,
# the wrapper it puts before a command in ~/bsh-vm/env/wrap_head, and a clone of a git repository in ~/blood. Run it on a VM.
import os,subprocess,sys,shutil,json
H='/home/user/h'; R=os.path.expanduser('~/blood'); B=os.path.expanduser('~/bsh-vm'); F=sys.argv[1]; N=sys.argv[2]; W=sys.argv[3]
head=open(B+'/env/wrap_head').read().rstrip()
P=f'{H}/.local/bin:{H}/.local/lib/bloodtools/bin:/usr/local/bin:/usr/bin:/bin'
base={'HOME':H,'PATH':P,'LANG':'C.UTF-8','SHELL':'/bin/bash','USER':'user','TERM':'dumb','GIT_PAGER':'cat','PAGER':'cat'}
D=os.path.dirname(F) or '.'
# name, script, ideal with search taken in, ideal with search left outside
S=[('git','git log -5 --oneline',['x:git log -5 --oneline']),
('ext (gh, uv, boat…)','/usr/bin/true x',['x:/usr/bin/true x']),
('git|nl|sed',f'git show HEAD:{F} | nl -ba | sed -n 1,200p',[f'x:git show HEAD:{F}','|','n','|','r:1,200']),
('rg',f'rg -n return {F}',[f'f:{F}','|','G:return']),
('cd&&git',f'cd {R} && git log -5 --oneline',['x:git log -5 --oneline']),
('git|sed',f'git show HEAD:{F} | sed -n 1,200p',[f'x:git show HEAD:{F}','|','r:1,200']),
('git|head','git diff HEAD~5 | head -100',['x:git diff HEAD~5','|','h:100']),
('grep',f'grep -n return {F}',[f'f:{F}','|','G:return']),
('grep|head',f'grep -n return {F} | head -20',[f'f:{F}','|','G:return','|','h:20']),
('rg|head',f'rg -n return {F} | head -20',[f'f:{F}','|','G:return','|','h:20']),
('cat',f'cat {F}',[f'f:{F}']),
('sed',f'sed -n 1,200p {F}',[f'f:{F}','|','r:1,200']),
('cat|head',f'cat {F} | head -50',[f'f:{F}','|','h:50']),
('for',f'for f in {F} {F} {F}; do echo $f; sed -n 1,20p $f; done',sum([[f'e:{F}',';',f'f:{F}','|','r:1,20',';'] for _ in range(3)],[])),
('git&&git','git status --short && git log -3 --oneline',['x:git status --short',';','x:git log -3 --oneline']),
('git|grep',f'git diff HEAD~5 | grep return',['x:git diff HEAD~5','|','g:return']),
('cd&&grep|head',f'cd {R} && grep -n return {F} | head -20',[f'f:{F}','|','G:return','|','h:20']),
('cd;sed',f'cd {R}; sed -n 1,200p {F}',[f'f:{F}','|','r:1,200']),
('git|grep|head',f'git diff HEAD~5 | grep return | head -20',['x:git diff HEAD~5','|','g:return','|','h:20']),
('ext|tail','/usr/bin/seq 1 500 | tail -20',['x:/usr/bin/seq 1 500','|','t:20']),
('sed;sed',f'sed -n 1,20p {F}; sed -n 40,60p {F}',[f'f:{F}','|','r:1,20',';',f'f:{F}','|','r:40,60']),
('true (shell alone)','true',['e:'])]
q=lambda s:"'"+s.replace("'","'\\''")+"'"
cl=lambda s:head+' eval '+q(s)+' && pwd -P >| /tmp/bench-cwd'
be={'BASH_ENV':H+'/.config/t3-task-cache/env'}
A=W=='ablation'
if A:
  steps=head.split(' && ')
  src=steps[0]
  cut=head.index("&& { { \\builtin test -x")
  X=[('bash -c true',['/bin/bash','-c','true'],{}),('+ BASH_ENV',['/bin/bash','-c','true'],be),('+ snapshot',['/bin/bash','-c',src+' && true'],be),
   ('+ shopt, unalias, LD_LIBRARY_PATH',['/bin/bash','-c',head[:cut]+' && true'],be),('+ rm guard',['/bin/bash','-c',head+' true'],be),('+ eval and pwd (all of claude)',['/bin/bash','-c',cl('true')],be),
   ('bash -lc true (codex)',['/bin/bash','-lc','true'],be),('rm guard probe alone',[H+'/.claude/rm-guard/x/rm','-f'],{}),('sh -c true',['/bin/sh','-c','true'],{}),('/usr/bin/true',['/usr/bin/true'],{}),('core true',[H+'/.local/lib/bloodtools/bin/true'],{}),
   ('ideal, claude, guard probe run',[B+'/ideal','-c','-g','e:'],{}),('ideal, claude, no probe',[B+'/ideal','-c','e:'],{}),('ideal, plain',[B+'/ideal','e:'],{})]
else:
  k,m=map(int,W.split('/')); X=[]
  for n,s,i in S[k::m]:
    X+=[(n+'\tplain',['/bin/bash','-c',s],{}),(n+'\tclaude',['/bin/bash','-c',cl(s)],be),(n+'\tcodex',['/bin/bash','-lc',s],be),(n+'\tideal',[B+'/ideal']+i,{}),(n+'\tideal-claude',[B+'/ideal','-c','-g']+i,{})]
t=f'/tmp/cases.{os.getpid()}'; dirs=[]
for j,(n,a,e) in enumerate(X):
  d=f'{t}/{j}'; os.makedirs(d); dirs.append(d)
  open(d+'/argv','wb').write(b''.join(x.encode()+b'\0' for x in a)); open(d+'/env','wb').write(b''.join(f'{k}={v}'.encode()+b'\0' for k,v in {**base,**e}.items()))
if len(sys.argv)>4: # process counts and outputs
  for (n,a,e),d in zip(X,dirs):
    r=subprocess.run(['strace','-f','-qq','-e','trace=clone,clone3,vfork,fork,execve','-o',d+'/tr']+a,cwd=R,env={**base,**e},stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    tr=open(d+'/tr').read(); pr=len({l.split()[0] for l in tr.splitlines()}); import hashlib
    print(n,pr,len(r.stdout),hashlib.md5(r.stdout).hexdigest()[:6],r.stderr[:80].decode(),sep='\t')
else:
  o=subprocess.run([B+'/bench',N]+dirs,cwd=R,capture_output=True,text=True); sys.stderr.write(o.stderr)
  for (n,_,_),l in zip(X,o.stdout.splitlines()): print(n,*l.split('\t')[1:],sep='\t')
shutil.rmtree(t)
