"""Read only. Counts stamp execution records in stores on the release share.

Lists folder names only, opens no file, prints numbers only. Each folder is
listed once; a saved file's own folder (it holds "versions" or "stmeta") is not
entered further, because its records would sit directly in it.
Usage: python3 -I count-records.py <seconds allowed> <folder> [<folder> ...]
"""
import os
import sys
import time
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait

limit = float(sys.argv[1])
WORKERS = 8


def look(folder):
    names, subfolders = set(), []
    with os.scandir(folder) as entries:
        for entry in entries:
            names.add(entry.name)
            if entry.is_dir(follow_symlinks=False):
                subfolders.append(entry.path)
    saved_file = bool(names & {"versions", "stmeta"})
    record = bool(names & {"executions", "current-execution.json"})
    return saved_file, record, [] if saved_file else subfolders


for top in sys.argv[2:]:
    start = time.time()
    folders = saved = records = errors = 0
    with ThreadPoolExecutor(WORKERS) as pool:
        waiting = {pool.submit(look, top)}
        while waiting and time.time() - start < limit:
            done, waiting = wait(waiting, timeout=1, return_when=FIRST_COMPLETED)
            for job in done:
                folders += 1
                try:
                    is_saved, has_record, below = job.result()
                except OSError:
                    errors += 1
                    continue
                saved += is_saved
                records += has_record
                waiting |= {pool.submit(look, path) for path in below}
        for job in waiting:
            job.cancel()
    print(f"{'/'.join(top.split('/')[4:])}: saved files {saved}, with records "
          f"{records}, folders listed {folders}, unreadable {errors}, "
          f"{'complete' if not waiting else 'NOT COMPLETE'}, "
          f"{time.time() - start:.0f} s", flush=True)
