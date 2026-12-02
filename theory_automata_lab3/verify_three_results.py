from pathlib import Path
from itertools import product
from collections import defaultdict,deque
import xml.etree.ElementTree as E
D=Path(__file__).resolve().parent/'models'
def grammar(path,start_override=None):
 t=E.parse(path);rules=defaultdict(list)
 for p in t.findall('production'):rules[p.findtext('left')].append(p.findtext('right') or '')
 start=start_override or next(iter(rules))
 def run(w):
  todo=deque([(start,0)]);seen=set(todo)
  while todo:
   v,i=todo.popleft()
   for rhs in rules[v]:
    nv=rhs[-1] if rhs and rhs[-1].isupper() else None;prefix=rhs[:-1] if nv else rhs
    if not w.startswith(prefix,i):continue
    j=i+len(prefix)
    if nv is None:
     if j==len(w):return True
    elif (nv,j) not in seen:seen.add((nv,j));todo.append((nv,j))
  return False
 return run

def fa(path):
 t=E.parse(path);states=t.findall('.//state');start=next(x.get('id') for x in states if x.find('initial') is not None);fin={x.get('id') for x in states if x.find('final') is not None};tr=defaultdict(list)
 for p in t.findall('.//transition'):tr[p.findtext('from')].append((p.findtext('to'),p.findtext('read') or ''))
 def run(w):
  todo=deque([(start,0)]);seen=set(todo)
  while todo:
   v,i=todo.popleft()
   if v in fin and i==len(w):return True
   for nv,c in tr[v]:
    if w.startswith(c,i):
     z=(nv,i+len(c))
     if z not in seen:seen.add(z);todo.append(z)
  return False
 return run


def pda(path):
 t=E.parse(path);nodes=t.findall('.//state');start=next(x.get('id') for x in nodes if x.find('initial') is not None);final={x.get('id'):x.get('name') for x in nodes if x.find('final') is not None};tr=defaultdict(list)
 for x in t.findall('.//transition'):tr[x.findtext('from')].append(tuple(x.findtext(k) or '' for k in ['to','read','pop','push']))
 def run(w):
  todo=deque([(start,0,'Z')]);seen=set(todo);signals=set()
  while todo:
   q,i,st=todo.popleft()
   if i==len(w) and q in final:signals.add(final[q])
   for v,c,p,push in tr[q]:
    if not w.startswith(c,i) or not st.startswith(p):continue
    ns=push+st[len(p):];ni=i+len(c)
    if sum(c in 'abcd' for c in ns)>len(w)-ni:continue
    z=(v,ni,ns)
    if z not in seen:seen.add(z);todo.append(z)
  return signals
 return run

def moore(path):
 t=E.parse(path);nodes=t.findall('.//state');start=next(x.get('id') for x in nodes if x.find('initial') is not None);outs={x.get('id'):x.findtext('output') or '' for x in nodes};tr={}
 for x in t.findall('.//transition'):tr[x.findtext('from'),x.findtext('read') or '']=x.findtext('to')
 def run(w):
  q=start
  for c in w+'z':
   q=tr.get((q,c))
   if q is None:return set()
  return {outs[q]} if outs[q] else set()
 return run

def expected(w):
 if any(c not in 'abcd' for c in w):return set()
 if 'c' not in w:return {'y1'}
 return {'y2'} if all(i>0 and i+1<len(w) and w[i-1]=='d' and w[i+1]=='a' for i,c in enumerate(w) if c=='c') else {'y3'}

manual=[grammar(D/f'grammar_y{i}.jff') for i in [1,2,3]]
converted=[fa(D/f'fa_y{i}.jff') for i in [1,2,3]]
recovered=[grammar(D/f'auto_grammar_y{i}.jff') for i in [1,2,3]]
combined=[grammar(D/'03_auto_grammar_three_results.jff',v) for v in ['N','H','P']]
mp=pda(D/'02_pda_three_results.jff');reference=moore(D/'00_reference_moore.jff')
count=0
for n in range(7):
 for x in product('abcd',repeat=n):
  w=''.join(x);e=expected(w)
  for family in [manual,converted,recovered,combined]:assert {'y'+str(i) for i,f in enumerate(family,1) if f(w)}==e,w
  assert mp(w)==e and reference(w)==e,w
  count+=1
for w in ['az','a1','A','a=b']:
 assert not mp(w) and not reference(w)
 for family in [manual,converted,recovered,combined]:assert not any(f(w) for f in family)
print('PASS:',count,'words of length 0..6; exactly one matching y1/y2/y3 in every model. Invalid alphabet inputs rejected.')
