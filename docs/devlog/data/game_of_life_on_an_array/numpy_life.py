# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# The same generation in NumPy, as its tutorials write it (eight views added), timed the
# same way: the fastest of eleven rounds of at least 20 ms. Prints one line of JSON,
# nanoseconds per cell. Run by measure.sh with uv.
import json, time
import numpy as np

def step(board):
    around = (board[:-2, :-2] + board[:-2, 1:-1] + board[:-2, 2:] +
              board[1:-1, :-2] + board[1:-1, 2:] +
              board[2:, :-2] + board[2:, 1:-1] + board[2:, 2:])
    alive = board[1:-1, 1:-1] == 1
    result = np.zeros_like(board)
    result[1:-1, 1:-1] = (around == 3) | (alive & (around == 2))
    return result

def random_board(side, seed):
    board = np.zeros((side + 2, side + 2), dtype=np.uint8)
    x = seed
    for r in range(1, side + 1):
        for c in range(1, side + 1):
            x = (x * 75) % 65537
            if x % 10 < 3:
                board[r, c] = 1
    return board

sides = []
for side in [10, 100, 1000, 1024]:
    board = random_board(side, 2026)
    batch = max(1, 10_000 // (side * side))
    fastest = 1e30
    for _ in range(11):
        reps, start, elapsed = 0, time.perf_counter_ns(), 0
        while elapsed < 20_000_000:
            for _ in range(batch):
                step(board)
            reps += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    sides.append({"side": side, "numpy": round(fastest / (side * side), 2),
                  "alive_after": int(step(board).sum())})
print(json.dumps({"target": "NumPy " + np.__version__, "sides": sides}))
