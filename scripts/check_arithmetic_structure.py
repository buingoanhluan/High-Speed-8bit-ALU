"""Exhaustive arithmetic source-equation check (Python + NumPy, NOT an HDL simulator).

Evaluates the archived CLA equations, actual RCA adder connections, actual WTM
compressor connections and final rows, plus the array partial-product chain.
ALU flags, HDL elaboration, event scheduling and timing require RTL simulation.
"""
from pathlib import Path
import re
import numpy as np

ROOT = Path(__file__).resolve().parents[1]

def source(path):
    return re.sub(r'//[^\n]*', '', (ROOT / path).read_text(encoding='utf-8'))

def check_equal(name, got, expected):
    mismatches = int(np.count_nonzero(got != expected))
    if mismatches:
        raise AssertionError(f'{name}: {mismatches} mismatches')
    print(f'{name}: {expected.size}/{expected.size} PASS (source-equation check)')

def bit(val, i):
    return (val >> i) & 1

def full_adder(a,b,c):
    return a ^ b ^ c, (a & b) | (a & c) | (b & c)

def half_adder(a,b):
    return a ^ b, a & b

def cla4(a,b,cin):
    # Execute continuous equations from CLA_4bit.v, in source order.
    text = source('rtl/CLA_4bit.v')
    env = {'A': a, 'B': b, 'Cin': cin}
    def evaluate(expr):
        expr = " ".join(expr.split())
        if '{' in expr:
            expr = re.sub(r'\{([^{}]+)\}', lambda m: '('+' | '.join(f'(({evaluate_token(t.strip())}) << {j})' for j,t in enumerate(reversed(m.group(1).split(','))))+')', expr)
        expr = re.sub(r'\b([A-Za-z_]\w*)\[(\d+)\]',r'bit(\1,\2)',expr)
        # Indexed C signals are stored separately; use C packed below.
        return eval(expr, {'__builtins__': {}, 'bit': bit}, env)
    def evaluate_token(s):
        return s
    env['C'] = np.zeros_like(a)
    for lhs, rhs in re.findall(r'assign\s+([^=]+?)\s*=\s*([^;]+);', text):
        lhs=lhs.strip(); val=evaluate(rhs.strip())
        m=re.fullmatch(r'C\[(\d+)\]',lhs)
        if m:
            env['C'] |= (val & 1) << int(m[1])
        else:
            env[lhs]=val
    return env['Sum'],env['Cout'],env['PG'],env['GG']

def check_adders():
    a,b,c=np.indices((256,256,2),dtype=np.uint32)
    a,b,c=(x.ravel() for x in (a,b,c))
    # The two 4-bit instances and their port connections in CLA_8bit.v
    # are checked explicitly before evaluating the same cascade.
    top=re.sub(r'\s+','',source('rtl/CLA_8bit.v'))
    assert 'assignC_High=GG_Low|(PG_Low&Cin);' in top
    assert 'CLA_4bitCLA_Low(.A(A[3:0]),.B(B[3:0]),.Cin(Cin),.Sum(Sum_Low),.Cout(Cout_Low),.PG(PG_Low),.GG(GG_Low));' in top
    assert 'CLA_4bitCLA_High(.A(A[7:4]),.B(B[7:4]),.Cin(C_High),.Sum(Sum_High),.Cout(Cout_Hight),.PG(),.GG());' in top
    assert 'assignSum={Sum_High,Sum_Low};' in top and 'assignCout=Cout_Hight;' in top
    lo,_,pg,gg=cla4(a&15,b&15,c)
    hi,cout,_,_=cla4(a>>4,b>>4,gg|(pg&c))
    check_equal('CLA',lo|(hi<<4)|(cout<<8),a+b+c)
    # Evaluate actual RCA named-port connections.
    env={'Cin':c,'Cout':None,'carry[0]':c}
    for i in range(8): env[f'A[{i}]']=bit(a,i);env[f'B[{i}]']=bit(b,i)
    instances=re.findall(r'WTM_FA\s+fa\d+\s*\((.*?)\)\s*;',source('baseline/RCA_8bit.v'),re.S)
    assert len(instances)==8
    for inst in instances:
        ports=dict(re.findall(r'\.(\w+)\s*\(\s*([^()]+?)\s*\)',inst))
        env[ports['sum']],env[ports['carry']]=full_adder(*(env[ports[p]] for p in ['a','b','cin']))
    result=sum(env[f'Sum[{i}]']<<i for i in range(8)) | (env['Cout']<<8)
    check_equal('RCA',result,a+b+c)

def check_multipliers():
    a,b=np.indices((256,256),dtype=np.uint32);a=a.ravel();b=b.ravel()
    text=source('rtl/WallaceTreeMultiplier_8bit.v')
    env={}
    # Confirm and evaluate each partial-product assignment as written.
    pp=re.findall(r'assign\s+pp(\d+)\s*=\s*A\s*&\s*\{8\{B\[(\d+)\]\}\}\s*;',text)
    assert len(pp)==8
    for p,k in pp:
        for j in range(8):env[f'pp{p}[{j}]']=bit(a,j)&bit(b,int(k))
    instances=re.findall(r'WTM_(HA|FA)\s+\w+\s*\(([^;]+)\)\s*;',text)
    assert len(instances)==61, len(instances)
    for kind,ports in instances:
        ports=[p.strip() for p in ports.split(',')]
        env[ports[-2]],env[ports[-1]]=(full_adder if kind=='FA' else half_adder)(*(env[p] for p in ports[:-2]))
    rows=[]
    for row in ['row0','row1']:
        m=re.search(r'assign\s+'+row+r'\s*=\s*\{([^}]+)\}',text,re.S)
        tokens=[p.strip() for p in m[1].split(',')];assert len(tokens)==17
        rows.append(sum((0 if p=="1'b0" else env[p])<<i for i,p in enumerate(reversed(tokens))))
    assert re.search(r'assign\s+final_sum\s*=\s*row0\s*\+\s*row1\s*;',text)
    assert re.search(r'assign\s+Product\s*=\s*final_sum\[15:0\]\s*;',text)
    check_equal('Wallace Tree',rows[0]+rows[1],a*b)
    text=source('baseline/Array_Multiplier8bit.v')
    env={}
    for p,k,shift in re.findall(r"assign\s+(pp\d+)\s*=\s*\(\{8'b0,\s*A\s*&\s*\{8\{B\[(\d+)\]\}\}\}\)\s*<<\s*(\d+)\s*;",text):
        env[p]=(a*bit(b,int(k)))<<int(shift)
    assert len(env)==8
    for dest,lhs,rhs in re.findall(r'assign\s+(\w+)\s*=\s*(\w+)\s*\+\s*(\w+)\s*;',text):env[dest]=(env[lhs]+env[rhs])&65535
    check_equal('Array partial-product chain',env['Product'],a*b)

if __name__=='__main__':
    check_adders()
    check_multipliers()
    print('Total arithmetic comparisons: 393216. Not HDL simulation or timing sign-off.')
