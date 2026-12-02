from pathlib import Path
from collections import defaultdict,deque
from itertools import product
import xml.etree.ElementTree as E
import json
D=Path(__file__).resolve().parent
EXPECTED=[('S','A'),('S','Bb'),('A','aB'),('B','ba'),('B','cAa')]
P=[(x.findtext('left'),x.findtext('right') or '') for x in E.parse(D/'lab5_variant13.jff').findall('production')]
assert P==EXPECTED, 'The saved grammar does not match variant 13'
G=defaultdict(list)
for a,b in P:G[a].append(b)
N=set(G);T=set('abc')
FIRST={x:set() for x in N}
changed=True
while changed:
 changed=False
 for A,rhs in P:
  old=len(FIRST[A]);nullable=True
  for x in rhs:
   FIRST[A]|=(FIRST[x]-{''}) if x in N else {x}
   if x not in N or '' not in FIRST[x]:nullable=False;break
  if nullable:FIRST[A].add('')
  changed|=len(FIRST[A])!=old
FOLLOW={x:set() for x in N};FOLLOW['S'].add('$');changed=True
while changed:
 changed=False
 for A,rhs in P:
  trailer=FOLLOW[A].copy()
  for x in reversed(rhs):
   if x in N:
    old=len(FOLLOW[x]);FOLLOW[x]|=trailer;changed|=len(FOLLOW[x])!=old
    trailer=(trailer|FIRST[x]-{''}) if '' in FIRST[x] else FIRST[x].copy()
   else:trailer={x}
M={}
for i,(A,rhs) in enumerate(P,1):
 look=FIRST[rhs[0]] if rhs[0] in N else {rhs[0]}
 for c in look:
  assert (A,c) not in M,'LL conflict';M[A,c]=rhs
assert FIRST=={'S':{'a','b','c'},'A':{'a'},'B':{'b','c'}}
assert FOLLOW=={'S':{'$'},'A':{'a','$'},'B':{'a','b','$'}}
def parse(w):
 if any(x not in T for x in w):return False,[]
 stack=['$','S'];inp=w+'$';pos=0;rows=[]
 for k in range(1000):
  old=''.join(reversed(stack));rest=inp[pos:];x=stack[-1];look=inp[pos]
  if x=='$' and look=='$':rows.append((old,rest,'Принять'));return True,rows
  if x in T or x=='$':
   if x!=look:rows.append((old,rest,'Ошибка: символы не совпадают'));return False,rows
   stack.pop();pos+=1;rows.append((old,rest,'Считать '+x));continue
  rhs=M.get((x,look))
  if rhs is None:rows.append((old,rest,'Ошибка: пустая ячейка M['+x+','+look+']'));return False,rows
  stack.pop();stack.extend(reversed(rhs));rows.append((old,rest,x+' → '+rhs))
 raise RuntimeError('No halt')
def generate(maxlen):
 todo=deque(['S']);seen={'S'};words=set()
 while todo:
  s=todo.popleft()
  # Every nonterminal yields at least two terminals (S,A at least three).
  if sum(c in T for c in s)>maxlen:continue
  j=next((i for i,c in enumerate(s) if c in N),None)
  if j is None:
   if len(s)<=maxlen:words.add(s)
   continue
  for rhs in G[s[j]]:
   z=s[:j]+rhs+s[j+1:]
   if z not in seen:seen.add(z);todo.append(z)
 return words
words=[]
for n in range(4):words.extend(['a'+'ca'*n+'b'+'a'*(n+1),'ca'*n+'b'+'a'*(n+1)+'b'])
words+=['','a','b','c','ab','ba','abb','abaa','cabaa','caba','acaba','acabaab']
expected=[]
for w in words:
 ok,trace=parse(w);expected.append({'input':w,'accepted':ok,'trace':trace})
lang=generate(9);count=0
for n in range(10):
 for v in product('abc',repeat=n):
  w=''.join(v);ok,_=parse(w);assert ok==(w in lang),w;count+=1
assert len(lang)==6
result={'productions':P,'first':{k:sorted(v) for k,v in FIRST.items()},'follow':{k:sorted(v) for k,v in FOLLOW.items()},'table':{a+','+c:rhs for (a,c),rhs in M.items()},'exhaustive_max_length':9,'exhaustive_word_count':count,'accepted_up_to_9':sorted(lang),'tests':expected}
(D/'verification.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
print('PASS: FIRST/FOLLOW, 6 nonempty LL(1) cells, no conflicts;',count,'words checked against independent derivation generation')
for t in expected:print(repr(t['input']),t['accepted'])
