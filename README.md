# ARKON CONNECTA

Windows launcher/helper for testing a Minecraft Bedrock server through the console LAN list using the official NetherNetProxy.

## Important compatibility note

This is NOT a universal Bedrock server converter. NetherNetProxy requires a Bedrock Dedicated Server that supports NetherNet transport. A normal Paper + Geyser server is not made compatible just by running this launcher.

PlayStation compatibility is not confirmed by the upstream project; its documented test coverage is Xbox and Windows PC. The PC and console must be on the same local network.

## Requirements

- Windows 10/11, 64-bit
- PowerShell and Windows built-in tools
- PC and console on the same LAN / Wi-Fi (not guest Wi-Fi or isolated networks)
- UDP port 7551 available on the PC
- Target server must expose the NetherNet signaling endpoint /v1/join and its UDP game ports must be reachable directly by the console

## Start

1. Download this repository (Code -> Download ZIP) and extract it.
2. Double-click START_ARKON_CONNECTA.bat.
3. Enter the server hostname/IP and TCP signaling port.
4. The launcher checks compatibility before starting the proxy.
5. Open Minecraft on the console and check the LAN games list.

The launcher downloads the official Windows release from the upstream NetherNetProxy GitHub Releases page and checks the archive against the published SHA256SUMS file before extracting it.

## Troubleshooting

- HTTP 404 / check failed: the server probably does not offer NetherNet at /v1/join.
- Server appears in LAN but joining fails: verify the server TCP signaling port and UDP game-port range are reachable directly from the console.
- No LAN entry: make sure PC and console share the same broadcast network and Windows Firewall allows the proxy UDP traffic.
- Do not use this with a Paper + Geyser server unless that backend has separately been configured to provide the required NetherNet transport.

## Upstream

- https://github.com/FlowLabsWorks/NetherNetProxy
- https://github.com/FlowLabsWorks/NetherNetProxy/releases

This repository is a launcher/helper, not a fork of the proxy. It does not request or store Microsoft account passwords.
