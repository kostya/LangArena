# Etc::LogParser: counts the matches of thirteen regular expressions in the log of a web server
import re
from bench import Benchmark, config_i64, run_benchmarks

PATTERNS = [
    ("errors", re.compile(r" [5][0-9]{2} | [4][0-9]{2} ")),
    ("bots", re.compile(r"(?i)bot|crawler|scanner|spider|indexing|crawl|robot|spider")),
    ("suspicious", re.compile(r"(?i)etc/passwd|wp-admin|\.\./")),
    ("ips", re.compile(r"\d+\.\d+\.\d+\.35")),
    ("api_calls", re.compile(r'/api/[^ "]+')),
    ("post_requests", re.compile(r"POST [^ ]* HTTP")),
    ("auth_attempts", re.compile(r"(?i)/login|/signin")),
    ("methods", re.compile(r"(?i)get|post|put")),
    ("emails", re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}")),
    ("passwords", re.compile(r'password=[^&\s"]+')),
    ("tokens", re.compile(r'token=[^&\s"]+|api[_-]?key=[^&\s"]+')),
    ("sessions", re.compile(r'session[_-]?id=[^&\s"]+')),
    ("peak_hours", re.compile(r"\[\d+/\w+/\d+:1[3-7]:\d+:\d+ [+\-]\d+\]")),
]

IPS = [f"192.168.1.{i}" for i in range(1, 256)]
METHODS = ["GET", "POST", "PUT", "DELETE"]
PATHS = ["/index.html", "/api/users", "/admin",
         "/images/logo.png", "/etc/passwd", "/wp-admin/setup.php"]
STATUSES = [200, 201, 301, 302, 400, 401, 403, 404, 500, 502, 503]
AGENTS = ["Mozilla/5.0", "Googlebot/2.1", "curl/7.68.0", "scanner/2.0"]
USERS = ["john", "jane", "alex", "sarah", "mike", "anna", "david", "elena"]
DOMAINS = ["example.com", "gmail.com", "yahoo.com", "hotmail.com", "company.org", "mail.ru"]

def log_line(i: int) -> str:
    domain = DOMAINS[i % len(DOMAINS)]
    if i % 3 == 0:
        path = f"/login?email={USERS[i % len(USERS)]}{i % 100}@{domain}&password=secret{i % 10000}"
    elif i % 5 == 0:
        path = "/api/data?token=" + "abcdef123456" * (i % 3 + 1)
    elif i % 7 == 0:
        path = f"/user/profile?session_id=sess_{i * 12345:x}"
    else:
        path = PATHS[i % len(PATHS)]
    return (f'{IPS[i % len(IPS)]} - - [{i % 31}/Oct/2023:{i % 60}:55:36 +0000] '
            f'"{METHODS[i % len(METHODS)]} {path} HTTP/1.1" '
            f'{STATUSES[i % len(STATUSES)]} 2326 "http://{domain}" "{AGENTS[i % len(AGENTS)]}"\n')

class LogParser(Benchmark):
    log: str = ""

    def prepare(self):
        log = ""
        for i in range(config_i64(self.name, "lines_count")):
            log += log_line(i)
        self.log = log

    def run(self, iteration: int):
        matches = {name: sum(1 for _ in regex.finditer(self.log)) for name, regex in PATTERNS}
        self.result +%= u32(sum(matches.values()))

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::LogParser": LogParser()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
