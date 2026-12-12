"""Store assessor decisions; never derive ratings from student/AI self-ratings."""
import json,pathlib,sys
B=pathlib.Path(__file__).parent
if __name__=='__main__':
    sys.stdin.reconfigure(encoding='utf-8')
    p=B/'manual-scores.json'; d=json.loads(p.read_text(encoding='utf-8'))
    for line in sys.stdin:
        if not line.strip():continue
        r=json.loads(line);d[r['nim']+'|'+r['kind']]=r
    p.write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf-8')
