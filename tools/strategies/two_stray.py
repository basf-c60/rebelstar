"""Who really destroyed the computer in the 2 Players games that a stray shot ended (two_games.txt)? Those games are played again and the computer's cell is looked at after every order and every shot.
If it goes while a Raider takes a step, the only thing that fires is the Operatives' opportunity fire; if it goes while a Raider fires, the shot was his."""
import json, multiprocessing, os
import plans2
from plans2 import *
import two


class Watched(Match):
    event = None

    def look(self, was, what):
        if was == 114 and self.cell(*ISAAC) != 114 and Watched.event is None:
            Watched.event = what

    def fire(self, target, key, shots=1, stop=None):
        was, v = self.cell(*ISAAC), self.cell(*target)
        n = super().fire(target, key, shots, stop)
        self.look(was, f'shot of {who(self.unit)} at {who(v)} at {target}, from {self.find(self.unit)}, with {two.N2.get(self.ub(self.unit, 19))}')
        return n

    def order(self, key):
        was, p = self.cell(*ISAAC), self.find(self.unit)
        x = super().order(key)
        self.look(was, f'opportunity fire of the other side while {who(self.unit)} stepped from {p}')
        return x


def who(u):
    return f'{" ".join((two.N2.get(u) or "?").split())} ({u})'


def play(k):
    plans2.Match, Watched.event = Watched, None
    r = match(k)
    return k, r['end'], r['turn'], r['side'], Watched.event


def run(log):
    games = [json.loads(l) for l in open(os.path.join(os.path.dirname(HERE), 'work', 'games_two.jsonl'))]
    jobs = sorted((r['plan'], r['level'], r['seed']) for r in games if 'stray' in r['notes'].get('how', ''))
    with multiprocessing.Pool(2) as pool:
        for k, end, turn, side, event in pool.imap(play, jobs):
            log(f'{k[0]} against {k[1]}, seed {k[2]}: {end} on turn {turn}, side {side}; the computer fell to: {event}')
