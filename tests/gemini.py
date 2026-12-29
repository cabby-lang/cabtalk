# gemini.py -- a pretend Gemini, for the tests: on 127.0.0.1:PORT, it takes
# generateContent as Google's does, writes what it was asked (the key, the
# model, the instructions, the turns) to LOG, and answers with a reply in
# the form Cabtalk asks for, as Gemini wraps it.
#   python3 gemini.py PORT LOG
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT, LOG = int(sys.argv[1]), sys.argv[2]
REPLY = {"latin": "Salvē! Ubi habitās?", "english": "Hello! Where do you live?", "correction": "", "note": "",
         "words": [{"form": "Salvē", "lemma": "salvē", "meaning": "hello", "grammar": "interj."},
                   {"form": "Ubi", "lemma": "ubi", "meaning": "where", "grammar": "adv."},
                   {"form": "habitās", "lemma": "habitō", "meaning": "live", "grammar": "2nd sg. pres. act."}],
         "learner_words": []}

class Gemini(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        with open(LOG, "a") as f:
            f.write("path " + self.path + "\n")
            f.write("key " + str(self.headers.get("x-goog-api-key")) + "\n")
            f.write("json " + body["generationConfig"]["responseMimeType"] + "\n")
            f.write("temperature " + str(body["generationConfig"].get("temperature")) + "\n")
            f.write("schema " + body["generationConfig"].get("responseSchema", {}).get("type", "none") + "\n")
            f.write("most " + str(body["generationConfig"].get("maxOutputTokens", "none")) + "\n")
            f.write("thinking " + body["generationConfig"].get("thinkingConfig", {}).get("thinkingLevel", "none") + "\n")
            f.write("instructions " + body["systemInstruction"]["parts"][0]["text"][:40] + "\n")
            last = body["contents"][-1]["parts"]
            f.write("audio " + ("yes" if any("inlineData" in p for p in last) else "no") + "\n")
            f.write("thinking level " + body["generationConfig"].get("thinkingConfig", {}).get("thinkingLevel", "none") + "\n")
            for c in body["contents"]:
                f.write("turn " + c["role"] + ": " + c["parts"][-1]["text"].replace("\n", " ") + "\n")
        reply = dict(REPLY)
        if "heard" in body["generationConfig"].get("responseSchema", {}).get("properties", {}):
            reply["heard"] = "Rōmae habitō."
        out = {"candidates": [{"content": {"role": "model", "parts": [{"text": json.dumps(reply, ensure_ascii=False)}]}}]}
        data = json.dumps(out).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *a):
        pass

HTTPServer(("127.0.0.1", PORT), Gemini).serve_forever()
