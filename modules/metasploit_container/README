## How It Works
- This module aims to configure a minimal environment that automatically sets up metasploit and runs it against a target host when it becomes responsive.
- Based on the selected variable, a specific attack script is uploaded to the container.
- Target IP is input as a variable and used to dynamically configure the attack script included.
- msf_start.sh.tpl templated the start script that installs msf, checks for the target host to be available on tcp/22 before launching the attack script. This logic may need to be altered when adding additional attack scripts and/or target hosts/apps.