# Projects

One folder per long lived program. Quests extend them in place rather than starting over.

| Folder | Starts at | What it becomes |
|--------|-----------|-----------------|
| `echo/` | E-Rank | your first client and server, kept as a test target |
| `relay/` | E-Rank | chat server, then epoll service, TLS service, cluster and peer to peer network |
| `pcap/` | E-Rank | capture decoder, then dissector table, filter compiler and capture engine |
| `tinystack/` | D-Rank | userspace TCP/IP stack on TUN and TAP |
| `dns/` | D-Rank | `mydig`, then `dnsr` (recursive) and `dnsa` (authoritative) |
| `toyhttp/` | E-Rank | static server, then HTTP/1.1, WebSocket, HTTP/2 and a proxy |
| `evloop/` | C-Rank | event loop library on epoll, kqueue and io_uring |
| `libnet/` | B-Rank | everything you wrote twice |

Give each a `Makefile` (or the build file of its language) with `all`, `test` and `clean` targets so the root `make test` finds it.
