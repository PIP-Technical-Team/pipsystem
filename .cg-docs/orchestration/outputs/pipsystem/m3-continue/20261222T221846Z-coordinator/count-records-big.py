"""Read only. For a folder with thousands of saved files: does each file's own
folder hold an "executions" folder (stamp creates it with the first record)?
One question per file, random order, so a partial count is a fair sample.
Usage: python3 -I count-records-big.py <seconds allowed> <folder>
"""
import os
import random
import sys
import time
from concurrent.futures import ThreadPoolExecutor

limit, top = float(sys.argv[1]), sys.argv[2]
names = [n for n in os.listdir(top) if not n.startswith(".")]
random.Random(1).shuffle(names)
start = time.time()


def ask(name):
    if time.time() - start > limit:
        return None
    try:
        os.stat(os.path.join(top, name, "executions"))
        return 1
    except FileNotFoundError:
        return 0
    except NotADirectoryError:
        return -1


with ThreadPoolExecutor(16) as pool:
    answers = [a for a in pool.map(ask, names)]
asked = [a for a in answers if a is not None and a >= 0]
print(f"{'/'.join(top.split('/')[4:])}: entries {len(names)}, folders asked "
      f"{len(asked)}, with records {sum(asked)}, plain files "
      f"{answers.count(-1)}, not reached {answers.count(None)}, "
      f"{time.time() - start:.0f} s", flush=True)
