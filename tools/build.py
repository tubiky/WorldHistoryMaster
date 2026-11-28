"""세계사 콘텐츠·퀴즈 JSON 생성: python3 tools/build.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from content_a import CIVILIZATION, ANCIENT_EMPIRES, EAST_ASIA, WEST_SOUTH_ASIA
from content_b import EUROPE, REVOLUTION, IMPERIALISM, CONTEMPORARY
from content_c import CIVILIZATION_2, ANCIENT_EMPIRES_2, EAST_ASIA_2, WEST_SOUTH_ASIA_2
from content_d import EUROPE_2, REVOLUTION_2, IMPERIALISM_2, CONTEMPORARY_2
from content_e import CIVILIZATION_3, ANCIENT_EMPIRES_3, EAST_ASIA_3, WEST_SOUTH_ASIA_3
from content_f import EUROPE_3, REVOLUTION_3, IMPERIALISM_3, CONTEMPORARY_3
from quiz import QUIZ
from quiz2 import QUIZ_2
from quiz3 import QUIZ_3

OUT = os.path.join(os.path.dirname(__file__), "..", "WorldHistoryMaster", "Resources", "ContentData")
# ID는 이 순서로 매겨진다. 이미 배포된 항목의 ID가 바뀌지 않도록 새 콘텐츠는 항상 뒤에 붙인다.
ERAS = [CIVILIZATION, ANCIENT_EMPIRES, EAST_ASIA, WEST_SOUTH_ASIA, EUROPE, REVOLUTION, IMPERIALISM, CONTEMPORARY,
        CIVILIZATION_2, ANCIENT_EMPIRES_2, EAST_ASIA_2, WEST_SOUTH_ASIA_2, EUROPE_2, REVOLUTION_2, IMPERIALISM_2, CONTEMPORARY_2,
        CIVILIZATION_3, ANCIENT_EMPIRES_3, EAST_ASIA_3, WEST_SOUTH_ASIA_3, EUROPE_3, REVOLUTION_3, IMPERIALISM_3, CONTEMPORARY_3]
THEMES = {"국가 & 제국","정치 & 사건","전쟁","조약 & 외교","혁명 & 개혁","제도 & 사회","종교 & 사상","문화 & 예술","경제 & 교류","과학 & 기술","인물"}
TYPES = {"mc": "multipleChoice", "ox": "ox", "fill": "fillBlank", "year": "yearGuess"}

def cid(n): return f"33333333-0000-0000-0000-{n:012d}"
def qid(n): return f"44444444-0000-0000-0000-{n:012d}"

ids, contents, n = {}, [], 0
for era, items in ERAS:
    keys = []
    for key, theme, title, year, label, summary, detail, tags in items:
        assert key not in ids, key
        assert theme in THEMES, (key, theme)
        n += 1; ids[key] = cid(n); keys.append(key)
        contents.append(dict(id=cid(n), era=era, theme=theme, title=title, summary=summary, detail=detail,
                             year=year, yearLabel=label, imageNames=[], tags=tags, packageID=None, relatedContentIDs=[], _key=key))
    # 같은 시대에서 앞뒤 항목을 관련 콘텐츠로 연결
    for i, key in enumerate(keys):
        rel = [ids[k] for k in keys[max(0, i-1):i+2] if k != key]
        next(c for c in contents if c["_key"] == key)["relatedContentIDs"] = rel

quiz = []
for i, (key, t, q, opts, ans, expl, diff) in enumerate(QUIZ + QUIZ_2 + QUIZ_3, 1):
    assert key in ids, key
    assert diff in ("easy", "medium", "hard")
    if t in ("mc", "fill"):
        assert len(opts) == 4 and len(set(opts)) == 4 and ans in opts, q
    elif t == "ox": assert ans in ("O", "X") and opts is None
    else: assert ans.lstrip("-").isdigit() and opts is None
    quiz.append(dict(id=qid(i), contentID=ids[key], type=TYPES[t], question=q, options=opts,
                     correctAnswer=ans, explanation=expl, difficulty=diff, imageName=None))

for c in contents: del c["_key"]
contents.sort(key=lambda c: c["year"])
json.dump(contents, open(os.path.join(OUT, "world_history.json"), "w"), ensure_ascii=False, indent=1)
json.dump(quiz, open(os.path.join(OUT, "quiz_questions.json"), "w"), ensure_ascii=False, indent=1)
from collections import Counter
print("contents", len(contents), Counter(c["era"] for c in contents))
print("quiz", len(quiz), Counter(q["type"] for q in quiz))
print("themes", Counter(c["theme"] for c in contents))
