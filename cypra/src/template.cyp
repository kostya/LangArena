# Template::Regex and Template::Parse: replaces every {{ NAME }} in a page by its value
import re
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_str, checksum_bytes

FIRST_NAMES = ["John", "Jane", "Bob", "Alice", "Charlie", "Diana", "Sarah", "Mike"]
LAST_NAMES = ["Smith", "Johnson", "Brown", "Taylor", "Wilson", "Davis", "Miller", "Jones"]
CITIES = ["New York", "Los Angeles", "Chicago", "Houston", "Phoenix", "San Francisco"]
LOREM = ("Lorem {ipsum} dolor {sit} amet, consectetur adipiscing elit. "
    "Sed do eiusmod tempor incididunt ut labore {et} dolore magna aliqua. ")

class Template(Benchmark):
    text: str = ""
    vars: dict[str, str] = {}

    def prepare(self):
        self.vars = {"TITLE": "Template title"}
        text = "<html><body><h1>{{TITLE}}</h1><p>" + LOREM + "</p><table>"
        for i in range(config_i64(self.name, "count")):
            if i % 3 == 0:
                text += "<!-- {comment} -->"
            text += (f"<tr><td>{{{{ FIRST_NAME{i} }}}}</td><td>{{{{LAST_NAME{i}}}}}</td>"
                     f"<td>{{{{  CITY{i}  }}}}</td>")
            text += f"<td>{{balance: {i % 100}}}</td></tr>\n"
            self.vars[f"FIRST_NAME{i}"] = FIRST_NAMES[i % len(FIRST_NAMES)]
            self.vars[f"LAST_NAME{i}"] = LAST_NAMES[i % len(LAST_NAMES)]
            self.vars[f"CITY{i}"] = CITIES[i % len(CITIES)]
        self.text = text + "</table></body></html>"

PLACEHOLDER = re.compile(r"\{\{(.*?)\}\}")

class TemplateRegex(Template):
    rendered: str = ""

    def run(self, iteration: int):
        self.rendered = PLACEHOLDER.sub(lambda m: self.vars.get(m.group(1).strip(), ""), self.text)
        self.result +%= u32(len(self.rendered))

    def checksum(self) -> u32:
        return self.result +% checksum_str(self.rendered)

class TemplateParse(Template):
    rendered: list[u8] = []

    def run(self, iteration: int):
        text, n = self.text, len(self.text)
        rendered: list[u8] = []
        i = 0
        while i < n:
            if i + 1 < n and text[i] == "{" and text[i + 1] == "{":
                j = i + 2
                while j + 1 < n and (text[j] != "}" or text[j + 1] != "}"):
                    j += 1
                if j + 1 < n:
                    rendered += self.vars.get(text[i + 2:j].strip(), "").encode()
                    i = j + 2
                    continue
            rendered.append(u8(ord(text[i])))
            i += 1
        self.rendered = rendered
        self.result +%= u32(len(self.rendered))

    def checksum(self) -> u32:
        return self.result +% checksum_bytes(self.rendered)

def benchmarks() -> dict[str, Benchmark]:
    return {"Template::Regex": TemplateRegex(), "Template::Parse": TemplateParse()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
