# ARKON CONNECTA — NetherNet

Local web dashboard for the official NetherNetProxy. The dashboard runs on the PC in the same LAN as the console and announces a compatible Bedrock server in Minecraft's LAN list.

## Run on Windows 10/11 (64-bit)
1. Install Node.js 20 or newer.
2. Extract the ZIP.
3. Run `setup-proxy.bat` to download the official Windows x64 NetherNetProxy release and verify its SHA256 checksum.
4. Run `start.bat`, then open http://127.0.0.1:4173.
5. Enter the server hostname and TCP signaling port, click Test Server, then Start LAN Announcement.

## Server and network requirements
- The backend must be Bedrock Dedicated Server with `transport=nethernet`. This does not convert RakNet or a normal Paper + Geyser server.
- The server must answer at `http(s)://HOST:PORT/v1/join`.
- The console must be able to reach the server's TCP signaling port and UDP `server-udp-ports` range directly.
- PC and console must share the same LAN/broadcast domain. UDP 7551 must be available and allowed by Windows Firewall.
- Some 26.70 clients may require HTTPS with a publicly trusted certificate.

## PS5 compatibility
The upstream project documents tests on Xbox and Windows PC. PlayStation and Switch are not yet tested by the upstream authors. Therefore PS5 operation cannot be guaranteed without a real console test. The dashboard's server test checks the server endpoint, not the PS5 connection.

## Privacy
The dashboard binds only to `127.0.0.1`. It does not ask for Microsoft credentials. After joining, the console connects directly to the server.

Upstream: https://github.com/FlowLabsWorks/NetherNetProxy
