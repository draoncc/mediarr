import configparser
import os

api_key = os.environ.get("QBIT_API_KEY")
if not api_key:
    raise RuntimeError("QBIT_API_KEY environment variable must be set and non-empty")

conf_path = "/config/qBittorrent/qBittorrent.conf"
os.makedirs(os.path.dirname(conf_path), exist_ok=True)

cfg = configparser.RawConfigParser()
cfg.optionxform = str
cfg.read(conf_path)

for section in ("LegalNotice", "WebUI"):
    if not cfg.has_section(section):
        cfg.add_section(section)

cfg.set("LegalNotice", "Accepted", "true")
cfg.set("WebUI", "AuthSubnetWhitelistEnabled", "true")
cfg.set("WebUI", "AuthSubnetWhitelist", "172.16.0.0/12, 192.168.0.0/16, 10.89.0.0/24")
cfg.set("WebUI", "LocalHostAuth", "false")
cfg.set("WebUI", "APIKey", api_key)

with open(conf_path, "w") as f:
    cfg.write(f, space_around_delimiters=False)
