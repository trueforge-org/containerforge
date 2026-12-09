from flask import Flask, Response, request
from acestream_search.acestream_search import get_options, main

app = Flask(__name__)

BOOLEAN_OPTIONS = {"quiet", "group_by_channels", "show_epg", "show_category", "json", "xml_epg", "debug", "url"}


@app.route("/")
@app.route("/search.m3u")
def search():
    args = {}
    for key, value in request.args.items():
        if key in ("help", "usage"):
            args[key] = True
        elif key in BOOLEAN_OPTIONS:
            args[key] = value.lower() not in ("", "0", "false", "no")
        elif key == "page_size":
            args[key] = int(value)
        elif key in ("query", "category", "proxy", "target", "after"):
            args[key] = value
        elif key == "name":
            args[key] = [value]
    opts = get_options(args)
    if "help" in args:
        return Response(opts.help, mimetype="text/plain")
    if "usage" in args:
        return Response(opts.usage, mimetype="text/plain")
    mimetype = "application/json" if opts.json else "text/xml" if opts.xml_epg else "audio/x-mpegurl"
    return Response("\n".join(main(opts)), mimetype=mimetype)
