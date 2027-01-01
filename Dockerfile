FROM kalilinux/kali-rolling:latest

# Fix Kali repositories and update
RUN echo "deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" > /etc/apt/sources.list && \
    echo "deb-src http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" >> /etc/apt/sources.list

# Update and install comprehensive Kali tools
RUN apt-get update && apt-get install -y \
    kali-tools-top10 \
    kali-tools-web \
    kali-tools-database \
    kali-tools-passwords \
    kali-tools-wireless \
    kali-tools-reverse-engineering \
    kali-tools-exploitation \
    kali-tools-social-engineering \
    kali-tools-sniffing-spoofing \
    kali-tools-post-exploitation \
    kali-tools-forensics \
    kali-tools-hardware \
    kali-tools-crypto-stego \
    kali-tools-vulnerability \
    kali-tools-web \
    kali-tools-information-gathering \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /app

# Create comprehensive MCP server
RUN cat > /app/mcp_server.py << 'EOF'
#!/usr/bin/env python3
import asyncio
import json
import subprocess
import logging
import sys
import os
from typing import Dict, Any

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class KaliMCPServer:
    def __init__(self):
        self.tools = {
            # Network Discovery & Scanning
            'nmap_scan': {'func': self.nmap_scan, 'params': ['target', 'scan_type']},
            'masscan_scan': {'func': self.masscan_scan, 'params': ['target', 'ports']},
            'zmap_scan': {'func': self.zmap_scan, 'params': ['target', 'port']},
            'netdiscover': {'func': self.netdiscover, 'params': ['interface']},
            'arp_scan': {'func': self.arp_scan, 'params': ['target']},
            
            # Web Application Testing
            'nikto_scan': {'func': self.nikto_scan, 'params': ['target']},
            'dirb_scan': {'func': self.dirb_scan, 'params': ['url', 'wordlist']},
            'gobuster_scan': {'func': self.gobuster_scan, 'params': ['url', 'wordlist']},
            'wpscan': {'func': self.wpscan, 'params': ['url']},
            'whatweb': {'func': self.whatweb, 'params': ['target']},
            'wafw00f': {'func': self.wafw00f, 'params': ['url']},
            'sqlmap_scan': {'func': self.sqlmap_scan, 'params': ['url', 'additional_params']},
            
            # SSL/TLS Testing
            'sslscan': {'func': self.sslscan, 'params': ['target']},
            'testssl': {'func': self.testssl, 'params': ['target']},
            
            # DNS Enumeration
            'dnsrecon': {'func': self.dnsrecon, 'params': ['domain']},
            'dnsenum': {'func': self.dnsenum, 'params': ['domain']},
            'fierce': {'func': self.fierce, 'params': ['domain']},
            
            # SMB/NetBIOS
            'enum4linux': {'func': self.enum4linux, 'params': ['target']},
            'smbclient': {'func': self.smbclient, 'params': ['target']},
            'nbtscan': {'func': self.nbtscan, 'params': ['target']},
            
            # Password Attacks
            'hydra_attack': {'func': self.hydra_attack, 'params': ['target', 'service', 'username', 'password_list']},
            'john_crack': {'func': self.john_crack, 'params': ['hash_file']},
            'hashcat_crack': {'func': self.hashcat_crack, 'params': ['hash', 'wordlist']},
            'cewl': {'func': self.cewl, 'params': ['url']},
            
            # Wireless Security
            'aircrack_ng': {'func': self.aircrack_ng, 'params': ['capture_file']},
            'wifite': {'func': self.wifite, 'params': ['interface']},
            
            # Information Gathering
            'theharvester': {'func': self.theharvester, 'params': ['domain', 'source']},
            'recon_ng': {'func': self.recon_ng, 'params': ['domain']},
            
            # Forensics
            'binwalk': {'func': self.binwalk, 'params': ['file']},
            'foremost': {'func': self.foremost, 'params': ['file']},
            'strings': {'func': self.strings, 'params': ['file']},
            
            # Steganography
            'steghide': {'func': self.steghide, 'params': ['file', 'passphrase']},
            'exiftool': {'func': self.exiftool, 'params': ['file']},
            
            # System Security
            'lynis': {'func': self.lynis, 'params': []},
            'chkrootkit': {'func': self.chkrootkit, 'params': []},
            
            # General Tools
            'execute_command': {'func': self.execute_command, 'params': ['command']},
            'network_info': {'func': self.network_info, 'params': []},
            'port_scan': {'func': self.port_scan, 'params': ['target', 'ports']},
            'vulnerability_scan': {'func': self.vulnerability_scan, 'params': ['target']}
        }

    async def execute_command(self, command: str, timeout: int = 300) -> Dict[str, Any]:
        try:
            logger.info(f"Executing: {command}")
            process = await asyncio.create_subprocess_shell(
                command, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE
            )
            stdout, stderr = await asyncio.wait_for(process.communicate(), timeout=timeout)
            return {
                'success': True,
                'stdout': stdout.decode('utf-8', errors='ignore'),
                'stderr': stderr.decode('utf-8', errors='ignore'),
                'return_code': process.returncode
            }
        except Exception as e:
            return {'success': False, 'error': str(e), 'stdout': '', 'stderr': ''}

    # Network Discovery Tools
    async def nmap_scan(self, target: str, scan_type: str = 'basic') -> Dict[str, Any]:
        commands = {
            'basic': f'nmap {target}',
            'syn': f'nmap -sS {target}',
            'version': f'nmap -sV {target}',
            'os': f'nmap -O {target}',
            'aggressive': f'nmap -A {target}',
            'stealth': f'nmap -sS -T2 {target}',
            'udp': f'nmap -sU {target}',
            'vuln': f'nmap --script vuln {target}'
        }
        return await self.execute_command(commands.get(scan_type, commands['basic']))

    async def masscan_scan(self, target: str, ports: str = '1-1000') -> Dict[str, Any]:
        return await self.execute_command(f'masscan {target} -p {ports} --rate=1000')

    async def zmap_scan(self, target: str, port: str = '80') -> Dict[str, Any]:
        return await self.execute_command(f'zmap {target} -p {port}')

    async def netdiscover(self, interface: str = 'eth0') -> Dict[str, Any]:
        return await self.execute_command(f'netdiscover -i {interface} -P')

    async def arp_scan(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'arp-scan {target}')

    # Web Application Tools
    async def nikto_scan(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'nikto -h {target}')

    async def dirb_scan(self, url: str, wordlist: str = '/usr/share/wordlists/dirb/common.txt') -> Dict[str, Any]:
        return await self.execute_command(f'dirb {url} {wordlist}')

    async def gobuster_scan(self, url: str, wordlist: str = '/usr/share/wordlists/dirb/common.txt') -> Dict[str, Any]:
        return await self.execute_command(f'gobuster dir -u {url} -w {wordlist}')

    async def wpscan(self, url: str) -> Dict[str, Any]:
        return await self.execute_command(f'wpscan --url {url}')

    async def whatweb(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'whatweb {target}')

    async def wafw00f(self, url: str) -> Dict[str, Any]:
        return await self.execute_command(f'wafw00f {url}')

    async def sqlmap_scan(self, url: str, additional_params: str = '') -> Dict[str, Any]:
        return await self.execute_command(f'sqlmap -u "{url}" --batch {additional_params}')

    # SSL/TLS Tools
    async def sslscan(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'sslscan {target}')

    async def testssl(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'testssl.sh {target}')

    # DNS Tools
    async def dnsrecon(self, domain: str) -> Dict[str, Any]:
        return await self.execute_command(f'dnsrecon -d {domain}')

    async def dnsenum(self, domain: str) -> Dict[str, Any]:
        return await self.execute_command(f'dnsenum {domain}')

    async def fierce(self, domain: str) -> Dict[str, Any]:
        return await self.execute_command(f'fierce -dns {domain}')

    # SMB/NetBIOS Tools
    async def enum4linux(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'enum4linux {target}')

    async def smbclient(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'smbclient -L {target}')

    async def nbtscan(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'nbtscan {target}')

    # Password Attack Tools
    async def hydra_attack(self, target: str, service: str, username: str, password_list: str) -> Dict[str, Any]:
        return await self.execute_command(f'hydra -l {username} -P {password_list} {target} {service}')

    async def john_crack(self, hash_file: str) -> Dict[str, Any]:
        return await self.execute_command(f'john {hash_file}')

    async def hashcat_crack(self, hash: str, wordlist: str) -> Dict[str, Any]:
        return await self.execute_command(f'hashcat -m 0 {hash} {wordlist}')

    async def cewl(self, url: str) -> Dict[str, Any]:
        return await self.execute_command(f'cewl {url}')

    # Wireless Tools
    async def aircrack_ng(self, capture_file: str) -> Dict[str, Any]:
        return await self.execute_command(f'aircrack-ng {capture_file}')

    async def wifite(self, interface: str) -> Dict[str, Any]:
        return await self.execute_command(f'wifite -i {interface}')

    # Information Gathering
    async def theharvester(self, domain: str, source: str = 'google') -> Dict[str, Any]:
        return await self.execute_command(f'theharvester -d {domain} -b {source}')

    async def recon_ng(self, domain: str) -> Dict[str, Any]:
        return await self.execute_command(f'recon-ng -m recon/domains-hosts/google_site_web -o SOURCE={domain}')

    # Forensics Tools
    async def binwalk(self, file: str) -> Dict[str, Any]:
        return await self.execute_command(f'binwalk {file}')

    async def foremost(self, file: str) -> Dict[str, Any]:
        return await self.execute_command(f'foremost {file}')

    async def strings(self, file: str) -> Dict[str, Any]:
        return await self.execute_command(f'strings {file}')

    # Steganography Tools
    async def steghide(self, file: str, passphrase: str = '') -> Dict[str, Any]:
        return await self.execute_command(f'steghide extract -sf {file} -p "{passphrase}"')

    async def exiftool(self, file: str) -> Dict[str, Any]:
        return await self.execute_command(f'exiftool {file}')

    # System Security
    async def lynis(self) -> Dict[str, Any]:
        return await self.execute_command('lynis audit system')

    async def chkrootkit(self) -> Dict[str, Any]:
        return await self.execute_command('chkrootkit')

    # Basic utilities
    async def network_info(self) -> Dict[str, Any]:
        return await self.execute_command('ip addr show && echo "=== ROUTING ===" && ip route show')

    async def port_scan(self, target: str, ports: str = '1-1000') -> Dict[str, Any]:
        return await self.execute_command(f'nmap -p {ports} --open {target}')

    async def vulnerability_scan(self, target: str) -> Dict[str, Any]:
        return await self.execute_command(f'nmap --script vuln {target}')

    def generate_tool_schema(self, tool_name: str, tool_info: dict) -> dict:
        params = tool_info['params']
        properties = {}
        required = []
        
        param_descriptions = {
            'target': 'Target IP address or hostname',
            'url': 'Target URL',
            'domain': 'Target domain name',
            'file': 'File path',
            'command': 'Shell command to execute',
            'scan_type': 'Type of scan to perform',
            'wordlist': 'Path to wordlist file',
            'ports': 'Port range (e.g., 1-1000)',
            'service': 'Service to attack (ssh, ftp, etc.)',
            'username': 'Username for authentication',
            'password_list': 'Path to password list',
            'interface': 'Network interface',
            'hash_file': 'Path to hash file',
            'hash': 'Hash to crack',
            'capture_file': 'Wireless capture file',
            'source': 'Information source',
            'passphrase': 'Passphrase for extraction',
            'additional_params': 'Additional parameters'
        }
        
        for param in params:
            properties[param] = {
                'type': 'string',
                'description': param_descriptions.get(param, f'{param} parameter')
            }
            if param in ['target', 'url', 'domain', 'file', 'command']:
                required.append(param)
        
        return {
            'type': 'object',
            'properties': properties,
            'required': required
        }

    def run_stdio(self):
        logger.info("Starting comprehensive Kali MCP server")
        
        while True:
            try:
                line = sys.stdin.readline()
                if not line:
                    break
                    
                line = line.strip()
                if not line:
                    continue
                
                request = json.loads(line)
                
                if request.get('method') == 'initialize':
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {
                            'protocolVersion': '2025-06-18',
                            'capabilities': {'tools': {'listChanged': True}},
                            'serverInfo': {'name': 'comprehensive-kali-server', 'version': '2.0.0'}
                        }
                    }
                
                elif request.get('method') == 'notifications/initialized':
                    continue
                
                elif request.get('method') == 'tools/list':
                    tools_list = []
                    for tool_name, tool_info in self.tools.items():
                        tools_list.append({
                            'name': tool_name,
                            'description': f'Kali Linux tool: {tool_name}',
                            'inputSchema': self.generate_tool_schema(tool_name, tool_info)
                        })
                    
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {'tools': tools_list}
                    }
                
                elif request.get('method') == 'tools/call':
                    tool_name = request['params']['name']
                    arguments = request['params'].get('arguments', {})
                    
                    if tool_name in self.tools:
                        loop = asyncio.new_event_loop()
                        asyncio.set_event_loop(loop)
                        try:
                            result = loop.run_until_complete(self.tools[tool_name]['func'](**arguments))
                        finally:
                            loop.close()
                        
                        response = {
                            'jsonrpc': '2.0',
                            'id': request.get('id'),
                            'result': {
                                'content': [{
                                    'type': 'text',
                                    'text': f"Tool: {tool_name}\nSuccess: {result.get('success')}\n\nOutput:\n{result.get('stdout', '')}\n\nErrors:\n{result.get('stderr', '')}"
                                }]
                            }
                        }
                    else:
                        response = {
                            'jsonrpc': '2.0',
                            'id': request.get('id'),
                            'error': {'code': -32601, 'message': f'Tool not found: {tool_name}'}
                        }
                
                else:
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {'content': [{'type': 'text', 'text': 'Comprehensive Kali MCP Server ready'}]}
                    }
                
                print(json.dumps(response), flush=True)
                
            except json.JSONDecodeError:
                continue
            except KeyboardInterrupt:
                break
            except Exception as e:
                logger.error(f"Error: {e}")
                print(json.dumps({
                    'jsonrpc': '2.0',
                    'id': 1,
                    'error': {'code': -32603, 'message': str(e)}
                }), flush=True)

if __name__ == "__main__":
    server = KaliMCPServer()
    if len(sys.argv) > 1 and sys.argv[1] == '--stdio':
        server.run_stdio()
    else:
        print("Use --stdio flag for MCP mode")
EOF

# Make executable
RUN chmod +x /app/mcp_server.py

# Expose port
EXPOSE 3000

# Default command
CMD ["python3", "/app/mcp_server.py", "--stdio"]
The following is with 60+ tools
# Dockerfile — robust installs: try every package but skip failures so build doesn't abort
FROM kalilinux/kali-rolling:latest

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Fix Kali repositories and update
RUN echo "deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" > /etc/apt/sources.list && \
    echo "deb-src http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" >> /etc/apt/sources.list

# Set environment variables for non-interactive installation
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Minimal update and core utils
RUN apt-get update -y && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends apt-transport-https ca-certificates gnupg2 wget curl sudo python3 python3-pip git bash-completion procps && \
    rm -rf /var/lib/apt/lists/*

# Helper script: attempt apt-get install per-package; don't fail build on missing packages.
# Usage: /usr/local/bin/apt-install-robust.sh pkg1 pkg2 ...
RUN cat > /usr/local/bin/apt-install-robust.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [ $# -eq 0 ]; then
  echo "No packages specified"; exit 0
fi

# Refresh index once to reduce repeated updates
apt-get update -y || true

SKIPPED=()
INSTALLED=()

for pkg in "$@"; do
  echo ">>> TRY INSTALL: $pkg"
  # Try install the package; if fails, mark skipped and continue
  if apt-get install -y --no-install-recommends "$pkg"; then
    echo "+++ INSTALLED: $pkg"
    INSTALLED+=("$pkg")
  else
    echo "--- SKIP/MISSING: $pkg"
    SKIPPED+=("$pkg")
    # try to fix broken deps and continue
    apt-get -f install -y || true
    dpkg --configure -a || true
  fi
done

echo "SUMMARY: installed (${#INSTALLED[@]}), skipped (${#SKIPPED[@]})"
if [ ${#SKIPPED[@]} -gt 0 ]; then
  echo "SKIPPED LIST: ${SKIPPED[*]}"
fi
# Clean caches to keep layers smaller
apt-get clean || true
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
EOF
RUN chmod +x /usr/local/bin/apt-install-robust.sh

# ----------------------------
# Now attempt to install every package group you provided.
# Each apt group uses apt-install-robust.sh to avoid failing the build.
# ----------------------------

# Update once before heavy installs
RUN apt-get update -y && rm -rf /var/lib/apt/lists/*

# Install complete Kali Linux metapackages (will try and skip any missing)
RUN /usr/local/bin/apt-install-robust.sh \
    kali-linux-everything \
    kali-tools-top10 \
    kali-tools-information-gathering \
    kali-tools-vulnerability \
    kali-tools-web \
    kali-tools-database \
    kali-tools-passwords \
    kali-tools-wireless \
    kali-tools-reverse-engineering \
    kali-tools-exploitation \
    kali-tools-social-engineering \
    kali-tools-sniffing-spoofing \
    kali-tools-post-exploitation \
    kali-tools-forensics \
    kali-tools-hardware \
    kali-tools-crypto-stego \
    kali-tools-reporting \
    kali-tools-gpu \
    kali-tools-rfid \
    kali-tools-sdr \
    kali-tools-voip \
    kali-tools-windows-resources

# Install GUI environment and tools (original list)
RUN /usr/local/bin/apt-install-robust.sh \
    kali-desktop-xfce \
    xorg \
    xrdp \
    tigervnc-standalone-server \
    tigervnc-tools \
    novnc \
    websockify \
    firefox-esr \
    burpsuite \
    owasp-zap \
    wireshark \
    ghidra \
    ida-free \
    radare2 \
    gdb \
    maltego \
    recon-ng \
    bloodhound \
    armitage \
    cobalt-strike \
    social-engineer-toolkit \
    beef-xss \
    webscarab \
    paros \
    w3af \
    skipfish

# Metasploit framework & DB (install only, DO NOT start services here)
RUN /usr/local/bin/apt-install-robust.sh \
    metasploit-framework \
    metasploit-payloads \
    armitage \
    postgresql \
    postgresql-contrib

# Additional pentest tools
RUN /usr/local/bin/apt-install-robust.sh \
    nmap \
    masscan \
    zmap \
    unicornscan \
    hping3 \
    arping \
    fping \
    netdiscover \
    arp-scan \
    p0f \
    ettercap-text-only \
    ettercap-graphical \
    dsniff \
    tcpdump \
    tshark \
    wireshark-qt \
    ssldump \
    sslscan \
    testssl.sh \
    nikto \
    dirb \
    dirbuster \
    gobuster \
    wfuzz \
    ffuf \
    feroxbuster \
    whatweb \
    wafw00f \
    wpscan \
    joomscan \
    droopescan \
    sqlmap \
    commix \
    xsser \
    beef-xss \
    webscarab \
    paros \
    w3af-console \
    skipfish \
    wapiti \
    openvas \
    greenbone-security-assistant \
    lynis \
    chkrootkit \
    rkhunter \
    clamav \
    clamav-daemon

# Password cracking tools
RUN /usr/local/bin/apt-install-robust.sh \
    john \
    hashcat \
    hashcat-utils \
    hydra \
    medusa \
    ncrack \
    patator \
    crowbar \
    brutespray \
    thc-pptp-bruter \
    ophcrack \
    samdump2 \
    pwdump \
    mimikatz \
    responder \
    impacket-scripts \
    crackmapexec \
    kerbrute \
    ldapdomaindump \
    bloodhound.py \
    powershell \
    empire \
    covenant \
    cewl \
    crunch \
    cupp \
    maskprocessor \
    hashid \
    hash-identifier

# Wireless security tools
RUN /usr/local/bin/apt-install-robust.sh \
    aircrack-ng \
    wifite \
    reaver \
    pixiewps \
    bully \
    cowpatty \
    pyrit \
    kismet \
    kismet-plugins \
    hostapd \
    dnsmasq \
    hcxdumptool \
    hcxtools \
    wifiite2 \
    airgeddon \
    fluxion \
    linssid \
    wavemon \
    macchanger \
    spooftooph

# Forensics & steganography
RUN /usr/local/bin/apt-install-robust.sh \
    binwalk \
    foremost \
    scalpel \
    sleuthkit \
    autopsy \
    volatility3 \
    volatility \
    yara \
    strings \
    hexedit \
    xxd \
    bless \
    steghide \
    stegosuite \
    outguess \
    stegcracker \
    exiftool \
    pdfcrack \
    fcrackzip \
    rarcrack \
    unrar \
    p7zip \
    john-data \
    bulk-extractor \
    ddrescue \
    dc3dd \
    guymager \
    afflib-tools

# Information gathering
RUN /usr/local/bin/apt-install-robust.sh \
    theharvester \
    recon-ng \
    maltego \
    dmitry \
    whatweb \
    enum4linux \
    smbclient \
    nbtscan \
    onesixtyone \
    snmp \
    dnsrecon \
    dnsenum \
    fierce \
    dnsmap \
    dnstwist \
    sublist3r \
    amass \
    subfinder \
    assetfinder \
    httpx \
    nuclei \
    naabu \
    shodan \
    censys \
    photon \
    spiderfoot \
    osrframework \
    sherlock \
    maigret \
    social-analyzer

# Reverse engineering
RUN /usr/local/bin/apt-install-robust.sh \
    ghidra \
    radare2 \
    rizin \
    cutter \
    gdb \
    gdb-peda \
    pwndbg \
    gef \
    objdump \
    strings \
    ltrace \
    strace \
    hexdump \
    xxd \
    binutils \
    binwalk \
    upx-ucl \
    ida-free \
    jadx \
    apktool \
    dex2jar \
    smali \
    baksmali \
    androguard \
    mobsf

# Exploitation and related tools
RUN /usr/local/bin/apt-install-robust.sh \
    metasploit-framework \
    armitage \
    cobalt-strike \
    social-engineer-toolkit \
    beef-xss \
    empire \
    covenant \
    powershell-empire \
    unicorn \
    venom \
    shellter \
    evilginx2 \
    gophish \
    king-phisher \
    setoolkit \
    fluxion \
    wifiphisher \
    bettercap \
    mitm6 \
    responder \
    impacket-scripts \
    crackmapexec \
    bloodhound

# Database assessment tools
RUN /usr/local/bin/apt-install-robust.sh \
    sqlmap \
    sqlninja \
    bbqsql \
    jsql-injection \
    hexorbase \
    oscanner \
    sidguesser \
    tnscmd10g \
    odat \
    dbpwaudit

# VOIP tools
RUN /usr/local/bin/apt-install-robust.sh \
    enumiax \
    iaxflood \
    inviteflood \
    protos-sip \
    rtpbreak \
    rtpinsertsound \
    rtpmixsound \
    sctpscan \
    siparmyknife \
    sipp \
    sipvicious \
    svcrack \
    svcrash \
    svmap \
    svreport \
    svwar

# Hardware hacking
RUN /usr/local/bin/apt-install-robust.sh \
    arduino \
    dfu-util \
    minicom \
    openocd \
    screen \
    flashrom \
    ft232r-bitbang \
    galosh \
    glasgow \
    urjtag

# SDR
RUN /usr/local/bin/apt-install-robust.sh \
    gnuradio \
    gqrx-sdr \
    hackrf \
    rtl-sdr \
    uhd-host \
    cubicsdr \
    sdrpp \
    inspectrum \
    dump1090-fa \
    multimon-ng \
    kalibrate-rtl

# Additional utilities
RUN /usr/local/bin/apt-install-robust.sh \
    proxychains4 \
    tor \
    i2p \
    freenet \
    macchanger \
    spooftooph \
    dnsutils \
    whois \
    traceroute \
    mtr \
    iperf3 \
    netcat-openbsd \
    socat \
    ncat \
    pv \
    tree \
    htop \
    tmux \
    screen \
    vim \
    nano \
    git \
    curl \
    wget \
    python3 \
    python3-pip \
    ruby \
    golang \
    nodejs \
    npm

# Install Python packages for security tools (pip)
RUN pip3 install --no-cache-dir \
    scapy \
    requests \
    beautifulsoup4 \
    lxml \
    selenium \
    paramiko \
    pycrypto \
    pycryptodome \
    cryptography \
    pyopenssl \
    impacket \
    ldap3 \
    python-nmap \
    python-masscan \
    shodan \
    censys \
    virustotal-api \
    pwntools \
    ropper \
    capstone \
    keystone-engine \
    unicorn \
    angr \
    z3-solver \
    yara-python \
    volatility3 \
    rekall || true

# Install wordlists/packages that exist
RUN /usr/local/bin/apt-install-robust.sh \
    wordlists \
    seclists \
    dirb \
    dirbuster \
    wfuzz \
    rockyou || true

# Attempt rockyou download (best-effort)
RUN mkdir -p /usr/share/wordlists && \
    cd /usr/share/wordlists && \
    wget -O rockyou.txt.gz https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt || true && \
    gunzip -f rockyou.txt.gz || true

# Setup VNC and remote access
RUN mkdir -p /root/.vnc && \
    echo "kali" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd

# Create working directory
WORKDIR /app

# Create comprehensive MCP server with ALL tools (unchanged)
RUN cat > /app/mcp_server.py << 'EOF'
#!/usr/bin/env python3
import asyncio
import json
import subprocess
import logging
import sys
import os
import glob
from typing import Dict, Any

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ComprehensiveKaliServer:
    def __init__(self):
        # Auto-discover all installed tools
        self.tools = self.discover_tools()

    def discover_tools(self):
        """Automatically discover all available tools"""
        tools = {}
        
        # Common Kali tool locations
        tool_paths = ['/usr/bin', '/usr/local/bin', '/opt', '/usr/share']
        
        # Predefined tool categories with their binaries
        tool_categories = {
            # Network Discovery
            'nmap': {'cmd': 'nmap', 'params': ['target', 'options']},
            'masscan': {'cmd': 'masscan', 'params': ['target', 'ports']},
            'zmap': {'cmd': 'zmap', 'params': ['target', 'port']},
            'unicornscan': {'cmd': 'unicornscan', 'params': ['target']},
            'hping3': {'cmd': 'hping3', 'params': ['target', 'options']},
            'netdiscover': {'cmd': 'netdiscover', 'params': ['interface']},
            'arp_scan': {'cmd': 'arp-scan', 'params': ['target']},
            
            # Web Application Testing
            'nikto': {'cmd': 'nikto', 'params': ['target']},
            'dirb': {'cmd': 'dirb', 'params': ['url', 'wordlist']},
            'gobuster': {'cmd': 'gobuster', 'params': ['mode', 'url', 'wordlist']},
            'wpscan': {'cmd': 'wpscan', 'params': ['url']},
            'whatweb': {'cmd': 'whatweb', 'params': ['target']},
            'wafw00f': {'cmd': 'wafw00f', 'params': ['url']},
            'sqlmap': {'cmd': 'sqlmap', 'params': ['url', 'options']},
            'commix': {'cmd': 'commix', 'params': ['url']},
            'wfuzz': {'cmd': 'wfuzz', 'params': ['url', 'wordlist']},
            
            # Password Attacks
            'john': {'cmd': 'john', 'params': ['hash_file', 'options']},
            'hashcat': {'cmd': 'hashcat', 'params': ['hash', 'wordlist', 'mode']},
            'hydra': {'cmd': 'hydra', 'params': ['target', 'service', 'username', 'password_list']},
            'medusa': {'cmd': 'medusa', 'params': ['target', 'service', 'username', 'password_list']},
            'ncrack': {'cmd': 'ncrack', 'params': ['target', 'service']},
            'cewl': {'cmd': 'cewl', 'params': ['url']},
            'crunch': {'cmd': 'crunch', 'params': ['min', 'max', 'charset']},
            
            # Wireless Security
            'aircrack_ng': {'cmd': 'aircrack-ng', 'params': ['capture_file']},
            'airodump_ng': {'cmd': 'airodump-ng', 'params': ['interface']},
            'aireplay_ng': {'cmd': 'aireplay-ng', 'params': ['interface', 'options']},
            'wifite': {'cmd': 'wifite', 'params': ['interface']},
            'reaver': {'cmd': 'reaver', 'params': ['interface', 'bssid']},
            'kismet': {'cmd': 'kismet', 'params': ['interface']},
            
            # Information Gathering
            'theharvester': {'cmd': 'theharvester', 'params': ['domain', 'source']},
            'recon_ng': {'cmd': 'recon-ng', 'params': ['domain']},
            'maltego': {'cmd': 'maltego', 'params': ['target']},
            'dmitry': {'cmd': 'dmitry', 'params': ['target']},
            'enum4linux': {'cmd': 'enum4linux', 'params': ['target']},
            'smbclient': {'cmd': 'smbclient', 'params': ['target']},
            'nbtscan': {'cmd': 'nbtscan', 'params': ['target']},
            'dnsrecon': {'cmd': 'dnsrecon', 'params': ['domain']},
            'dnsenum': {'cmd': 'dnsenum', 'params': ['domain']},
            'fierce': {'cmd': 'fierce', 'params': ['domain']},
            'sublist3r': {'cmd': 'sublist3r', 'params': ['domain']},
            
            # Forensics
            'binwalk': {'cmd': 'binwalk', 'params': ['file']},
            'foremost': {'cmd': 'foremost', 'params': ['file']},
            'volatility': {'cmd': 'volatility', 'params': ['memory_dump', 'profile']},
            'strings': {'cmd': 'strings', 'params': ['file']},
            'autopsy': {'cmd': 'autopsy', 'params': ['case_dir']},
            
            # Steganography
            'steghide': {'cmd': 'steghide', 'params': ['file', 'passphrase']},
            'exiftool': {'cmd': 'exiftool', 'params': ['file']},
            'outguess': {'cmd': 'outguess', 'params': ['file']},
            
            # Reverse Engineering
            'ghidra': {'cmd': 'ghidra', 'params': ['file']},
            'radare2': {'cmd': 'radare2', 'params': ['file']},
            'gdb': {'cmd': 'gdb', 'params': ['binary']},
            'objdump': {'cmd': 'objdump', 'params': ['file', 'options']},
            'ltrace': {'cmd': 'ltrace', 'params': ['binary']},
            'strace': {'cmd': 'strace', 'params': ['binary']},
            
            # Metasploit
            'msfconsole': {'cmd': 'msfconsole', 'params': ['resource_file']},
            'msfvenom': {'cmd': 'msfvenom', 'params': ['payload', 'lhost', 'lport', 'format']},
            
            # System Analysis
            'lynis': {'cmd': 'lynis', 'params': ['mode']},
            'chkrootkit': {'cmd': 'chkrootkit', 'params': []},
            'rkhunter': {'cmd': 'rkhunter', 'params': ['mode']},
            'clamav': {'cmd': 'clamscan', 'params': ['path']},
            
            # Network Analysis
            'tcpdump': {'cmd': 'tcpdump', 'params': ['interface', 'filter']},
            'tshark': {'cmd': 'tshark', 'params': ['interface', 'filter']},
            'ettercap': {'cmd': 'ettercap', 'params': ['interface', 'targets']},
            
            # Custom command execution
            'execute_command': {'cmd': 'custom', 'params': ['command']},
            'metasploit_command': {'cmd': 'msfconsole', 'params': ['command']},
            'nmap_custom': {'cmd': 'nmap', 'params': ['target', 'custom_options']},
        }
        
        # Check which tools are actually installed
        for tool_name, tool_info in tool_categories.items():
            if tool_info['cmd'] != 'custom':
                if subprocess.run(['which', tool_info['cmd']], capture_output=True).returncode == 0:
                    tools[tool_name] = {
                        'func': self.execute_tool,
                        'cmd': tool_info['cmd'],
                        'params': tool_info['params']
                    }
            else:
                tools[tool_name] = {
                    'func': self.execute_custom_command,
                    'cmd': tool_info['cmd'],
                    'params': tool_info['params']
                }
        
        return tools

    async def execute_tool(self, **kwargs):
        """Execute any Kali tool with parameters"""
        tool_name = kwargs.get('tool_name', '')
        if tool_name not in self.tools:
            return {'success': False, 'error': 'Tool not found'}
        
        tool_info = self.tools[tool_name]
        cmd = tool_info['cmd']
        
        # Build command based on parameters
        command_parts = [cmd]
        
        # Add parameters based on tool requirements
        for param in tool_info['params']:
            if param in kwargs and kwargs[param]:
                command_parts.append(str(kwargs[param]))
        
        command = ' '.join(command_parts)
        return await self.execute_command(command)

    async def execute_custom_command(self, command: str) -> Dict[str, Any]:
        """Execute custom shell command"""
        return await self.execute_command(command)

    async def execute_command(self, command: str, timeout: int = 300) -> Dict[str, Any]:
        """Execute shell command with timeout"""
        try:
            logger.info(f"Executing: {command}")
            process = await asyncio.create_subprocess_shell(
                command,
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE
            )
            stdout, stderr = await asyncio.wait_for(process.communicate(), timeout=timeout)
            return {
                'success': True,
                'stdout': stdout.decode('utf-8', errors='ignore'),
                'stderr': stderr.decode('utf-8', errors='ignore'),
                'return_code': process.returncode
            }
        except Exception as e:
            logger.error(f"Command execution error: {str(e)}")
            return {'success': False, 'error': str(e), 'stdout': '', 'stderr': ''}

    def run_stdio(self):
        """Main MCP stdio loop"""
        logger.info(f"Starting comprehensive Kali server with {len(self.tools)} tools")
        
        while True:
            try:
                line = sys.stdin.readline()
                if not line:
                    break
                    
                line = line.strip()
                if not line:
                    continue
                
                request = json.loads(line)
                
                if request.get('method') == 'initialize':
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {
                            'protocolVersion': '2025-06-18',
                            'capabilities': {'tools': {'listChanged': True}},
                            'serverInfo': {'name': 'comprehensive-kali', 'version': '3.0.0'}
                        }
                    }
                
                elif request.get('method') == 'notifications/initialized':
                    continue
                
                elif request.get('method') == 'tools/list':
                    tools_list = []
                    for tool_name, tool_info in self.tools.items():
                        properties = {}
                        required = []
                        
                        for param in tool_info['params']:
                            properties[param] = {
                                'type': 'string',
                                'description': f'{param} parameter for {tool_name}'
                            }
                            if param in ['target', 'url', 'domain', 'file', 'command']:
                                required.append(param)
                        
                        tools_list.append({
                            'name': tool_name,
                            'description': f'Kali Linux tool: {tool_name} ({tool_info["cmd"]})',
                            'inputSchema': {
                                'type': 'object',
                                'properties': properties,
                                'required': required
                            }
                        })
                    
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {'tools': tools_list}
                    }
                
                elif request.get('method') == 'tools/call':
                    tool_name = request['params']['name']
                    arguments = request['params'].get('arguments', {})
                    arguments['tool_name'] = tool_name
                    
                    if tool_name in self.tools:
                        loop = asyncio.new_event_loop()
                        asyncio.set_event_loop(loop)
                        try:
                            result = loop.run_until_complete(self.tools[tool_name]['func'](**arguments))
                        finally:
                            loop.close()
                        
                        response = {
                            'jsonrpc': '2.0',
                            'id': request.get('id'),
                            'result': {
                                'content': [{
                                    'type': 'text',
                                    'text': f"Tool: {tool_name}\nCommand: {self.tools[tool_name]['cmd']}\nSuccess: {result.get('success')}\n\nOutput:\n{result.get('stdout', '')[:10000]}\n\nErrors:\n{result.get('stderr', '')[:5000]}"
                                }]
                            }
                        }
                    else:
                        response = {
                            'jsonrpc': '2.0',
                            'id': request.get('id'),
                            'error': {'code': -32601, 'message': f'Tool not found: {tool_name}'}
                        }
                
                else:
                    response = {
                        'jsonrpc': '2.0',
                        'id': request.get('id'),
                        'result': {'content': [{'type': 'text', 'text': f'Comprehensive Kali Server with {len(self.tools)} tools ready'}]}
                    }
                
                print(json.dumps(response), flush=True)
                
            except json.JSONDecodeError:
                continue
            except KeyboardInterrupt:
                break
            except Exception as e:
                logger.error(f"Error: {e}")
                print(json.dumps({
                    'jsonrpc': '2.0',
                    'id': 1,
                    'error': {'code': -32603, 'message': str(e)}
                }), flush=True)

if __name__ == "__main__":
    server = ComprehensiveKaliServer()
    if len(sys.argv) > 1 and sys.argv[1] == '--stdio':
        server.run_stdio()
    else:
        print(f"Comprehensive Kali Server with {len(server.tools)} tools available")
        print("Use --stdio flag for MCP mode")
EOF

# Make executable
RUN chmod +x /app/mcp_server.py || true

# NOTE: Do NOT start services during build. Initialize Metasploit DB at runtime in start script.
# Clean up apt caches
RUN apt-get autoremove -y || true && apt-get clean || true && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Create startup script: start services and initialize msfdb at runtime
RUN cat > /app/start_services.sh <<'EOF'
#!/bin/bash
set -euo pipefail
echo "Starting comprehensive Kali services..."
service postgresql start || true
# Initialize msfdb at runtime (best-effort)
if command -v msfdb >/dev/null 2>&1; then
  echo "Attempt msfdb init (runtime) ..."
  msfdb init || true
fi
service ssh start || true
service xrdp start || true
echo "All services started (or best-effort)"
cd /app
python3 mcp_server.py --stdio
EOF

RUN chmod +x /app/start_services.sh

# Expose ports
EXPOSE 3000 3389 5900 4444

# Set default command
CMD ["/app/start_services.sh"]
