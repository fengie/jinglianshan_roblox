"""Address choices by stable semantic paths. Never advance a shared RNG."""
import hashlib
import json
from dataclasses import dataclass


def derive(seed, *path):
    data = json.dumps([seed, *path], separators=(",", ":")).encode()
    return int.from_bytes(hashlib.sha256(data).digest()[:8], "big")


@dataclass(frozen=True)
class Scope:
    seed: int

    def child(self, kind, key, *revision):
        return Scope(derive(self.seed,kind,key,*revision))

    def pick(self, field, values):
        return values[derive(self.seed,"choice",field)%len(values)]

    def cycle(self, field, slot, values):
        """All variants appear once per run of consecutive slots."""
        return values[(derive(self.seed,"cycle",field)+slot)%len(values)]
