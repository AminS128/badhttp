# BadHTTP
This is an HTTP server. It is a single shell script. It barely works for one-file pages, most of the time. Use at your own risk. It has one option, path:

```sh badhttp.sh [path]```

Not specifying path will default to ~/Documents/js.
## Features
- Hosts the directory for GET requests. Any file in the directory can be accessed, and potentially files outside of the directory. There is no security implemented as of yet :)
## Known issues that are being worked on
- Concurrent requests fail. This includes Chrome prefetching resources during page download, so most sites don't work (major issue).
- Large files don't work. For now, 10 kB limit is enforced.
- Content-Type headers are not working.
