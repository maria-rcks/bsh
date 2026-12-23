import shlex,sys,json,gzip,collections,re,os
import tree_sitter_bash as b, tree_sitter as t
# shapes.py FILE.jsonl.gz PART PARTS OUT : counts only, one {"cmd": ...} per line. Names it doesn't know are counted as 'other'.
file=sys.argv[1]; part=int(sys.argv[2]); parts=int(sys.argv[3])
P=t.Parser(t.Language(b.language()))
BUILT=set('. : [ alias bg bind break builtin caller cd command compgen complete compopt continue declare dirs disown echo enable eval exec exit export false fc fg getopts hash help history jobs kill let local logout mapfile popd printf pushd pwd read readarray readonly return set shift shopt source suspend test times trap true type typeset ulimit umask unalias unset wait'.split())
KNOWN=set('cat head tail sed sort uniq wc cut tr grep rg egrep fgrep find ls git gh jq awk xargs node npx npm pnpm bun python python3 uv vp curl ssh scp rsync mkdir rm cp mv touch chmod ln tee sleep date timeout env nl diff stat file du df ps pgrep pkill lsof tar which bash sh zsh perl sqlite3 readlink realpath basename dirname seq md5sum sha256sum shasum base64 cmp comm paste od xxd strings make cargo tmux docker systemctl journalctl launchctl adb xcrun boat blacksmith fd bfd bgrep mktemp nohup nice id uname hostname tsc tsx yarn cmake gcc clang blood printenv test'.split())
C=collections.Counter(); cmds=collections.Counter(); shapes=collections.Counter(); feat=collections.Counter(); built=collections.Counter()
procs=collections.Counter(); ext=collections.Counter(); opts=collections.Counter()
FE={'pipeline','list','redirected_statement','heredoc_redirect','herestring_redirect','subshell','compound_statement','command_substitution','process_substitution','for_statement','c_style_for_statement','while_statement','if_statement','case_statement','function_definition','test_command','arithmetic_expansion','expansion','simple_expansion','array','ansi_c_string','brace_expression','negated_command','variable_assignment','file_redirect','extglob_pattern','subscript','declaration_command','unset_command','translated_string'}
CORE=set('cat head tail sed sort uniq wc cut tr nl basename dirname seq date readlink realpath base64 sleep md5sum sha256sum shasum tee'.split())
SEARCH=set('grep egrep fgrep rg ls find awk jq'.split())
def name(n,src):
  c=n.child_by_field_name('name')
  s=src[c.start_byte:c.end_byte].decode(errors='replace') if c else ''
  return s
def short(s):
  s=s.strip('\'"').lstrip('\\'); s=s.rsplit('/',1)[-1] if '/' in s else s
  return s if s in KNOWN or s in BUILT else ('$var' if s.startswith('$') else 'other')
def shape(n,src):
  ty=n.type
  if ty=='program': return ' ; '.join(filter(None,(shape(c,src) for c in n.named_children)))
  if ty=='command':
    return short(name(n,src))
  if ty=='pipeline': return ' | '.join(filter(None,(shape(c,src) for c in n.named_children)))
  if ty=='list':
    k=n.children; return ' '.join(filter(None,(shape(c,src) if c.is_named else c.type for c in k)))
  if ty=='redirected_statement':
    b=n.child_by_field_name('body'); return shape(b,src) if b else ''
  if ty=='comment': return ''
  if ty in('variable_assignment','variable_assignments'): return '='
  if ty in('declaration_command','unset_command'): return 'export'
  if ty=='test_command': return '['
  return {'for_statement':'for','while_statement':'while','if_statement':'if','subshell':'( )','compound_statement':'{ }','function_definition':'fn','case_statement':'case'}.get(ty,ty)
def walk(n,src,seen,st,inpipe,loop,insub):
  stack=[(n,False,False,False)]
  while stack:
    n,pipe,loop,fn=stack.pop(); ty=n.type
    if ty in FE: seen.add(ty)
    if ty=='ERROR' or n.is_missing: seen.add('PARSE_ERROR')
    if ty=='&' : seen.add('background')
    if ty in('command',):
      s=short(name(n,src))
      if s in BUILT:
        built[s]+=1; seen.add('b:'+s)
        if pipe: st['fork']+=1
      else:
        cmds[s]+=1; seen.add('x:'+s); st['ext']+=1; st['set'].append(s)
        if loop: seen.add('external_in_loop')
        if fn: seen.add('external_in_function')
      if s=='set':
        for m in re.findall(rb'-[a-z]+(?: pipefail)?',src[n.start_byte:n.end_byte]): opts[m.decode()[:16]]+=1
    if ty in('subshell','command_substitution','process_substitution'): st['fork']+=1
    if ty in('for_statement','while_statement','c_style_for_statement'): loop=True
    if ty=='function_definition': fn=True
    if ty in('for_statement','while_statement','if_statement','compound_statement','case_statement') and pipe: st['fork']+=1
    if ty in('simple_expansion','expansion'):
      s=src[n.start_byte:n.end_byte]
      for v in (b'BASH_',b'PIPESTATUS',b'RANDOM',b'SECONDS',b'LINENO',b'$?',b'$!',b'$$'):
        if v in s: seen.add('v:'+v.decode())
    kids=n.children
    for c in kids: stack.append((c, ty=='pipeline' or (pipe and ty in('redirected_statement','negated_command')), loop, fn))
for i,l in enumerate(gzip.open(file,'rt')):
  if i%parts!=part: continue
  src=json.loads(l)['cmd'].encode(errors='replace'); C['n']+=1; C['bytes']+=len(src)
  if b'\n' in src.strip(): C['multiline']+=1
  if b'shell-snapshots' in src: C['has_snapshot']+=1
  if re.match(rb'(/\S+/)?(ba|z)?sh -l?c ',src.strip()):
    try:
      a=shlex.split(src.decode())
      C['w:'+a[0].rsplit('/',1)[-1]+' '+a[1]+' argc'+str(min(len(a),5))]+=1
      if len(a)==3: src=a[2].encode()
      else: C['w_other']+=1
    except ValueError: C['w_unsplit']+=1
  tr=P.parse(src).root_node; seen=set(); st={'ext':0,'fork':0,'set':[]}
  walk(tr,src,seen,st,0,0,0)
  for s in seen: feat[s]+=1
  w=src.strip()
  if re.match(rb'(/\S+/)?(ba|z)?sh -l?c ',w): C['wrapped_shell_c']+=1
  procs[min(st['ext']+st['fork'],30)]+=1; ext[min(st['ext'],30)]+=1
  if 'PARSE_ERROR' in seen: C['parse_error']+=1
  # every external of the command is one we have or could take in: how many would be left
  INP=set('cat head tail sed sort uniq wc cut tr nl basename dirname seq date readlink realpath base64 env sleep md5sum sha256sum shasum grep egrep fgrep rg ls find'.split())
  rd=re.compile(rb'git(?: -C \S+| --no-pager| -c \S+)* (show|diff|log|status|grep|blame|ls-files|rev-parse|ls-tree|merge-base|branch|cat-file|show-ref|rev-list|remote|worktree|config)\\b')
  for tag,base in (('A',CORE),('B',CORE|SEARCH),('C',CORE|SEARCH|{'git'})):
    l=sum(1 for x in st['set'] if x not in base); m=len(st['set'])
    C[f'{tag}_absorbed']+=m-l
    if l==0 and m: C[f'{tag}_all']+=1
    # processes started today beside the shell, and after: bash execs a lone simple last command
    C[f'{tag}_left']+=l
  left=sum(1 for s in st['set'] if s not in INP); C['ext_total']+=st['ext']; C['ext_absorbable']+=st['ext']-left; C['fork_total']+=st['fork']
  if left==0: C['all_absorbable']+=1
  if left<=1 and st['ext']>1: C['one_left']+=1
  if len(src)<4000: shapes[shape(tr,src)[:160]]+=1
json.dump({k:dict(v) for k,v in dict(C=C,cmds=cmds,shapes=dict(shapes.most_common(3000)),feat=feat,built=built,procs=procs,ext=ext,opts=opts).items()},open(sys.argv[4],'w'))
